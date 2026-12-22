// @ts-check
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import luaparse from "luaparse";

process.chdir(fileURLToPath(new URL("..", import.meta.url)));
const root = ".config/nvim";
const files = execFileSync("git", ["ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", root],
    { encoding: "utf8" }).split("\0").filter(path => path.endsWith(".lua") && existsSync(path));
const baseline = JSON.parse(readFileSync("checks/lua-baseline.json", "utf8"));
const targets = [];
let count = 0;

/** @param {string} path @param {string} source @returns {void} */
function annotations(path, source) {
    const lines = source.split("\n");
    const tree = luaparse.parse(source, { locations: true, luaVersion: "LuaJIT" });
    const docs = new Map(tree.comments.filter(c => c.raw.startsWith("---"))
        .map(c => [c.loc.start.line, c.raw.trim()]));
    const seen = new Set();
    for (const node of declarations(tree)) {
        count++;
        const line = node.loc.start.line;
        const message = path + ":" + line + ": expected @param for each argument and @return above " + lines[line - 1].trim();
        assert(!seen.has(line), message);
        seen.add(line);
        checkSignature(node, documentation(docs, line), message);
    }
}

/** @param {any} node @returns {Generator<any>} */
function* declarations(node) {
    if (!(node instanceof Object)) return;
    if (node.type === "FunctionDeclaration") yield node;
    for (const child of Object.values(node)) yield* declarations(child);
}

/** @param {Map<number, string>} docs @param {number} line @returns {string[]} */
function documentation(docs, line) {
    const block = [];
    for (let i = line - 1; docs.has(i); i--) block.push(docs.get(i));
    return block;
}

/** @param {any} parameter @returns {string} */
function parameterName(parameter) {
    return parameter.name ?? "...";
}

/** @param {any} node @param {string[]} block @param {string} message @returns {void} */
function checkSignature(node, block, message) {
    const params = block.map(s => s.match(/^---@param\s+(\S+?)\??\s+\S/)?.[1]).filter(Boolean);
    const names = node.parameters.map(parameterName);
    assert(block.some(s => /^---@return\s+\S/.test(s)), message);
    assert.equal(params.length, names.length, message);
    assert(names.every(name => params.includes(name)), message);
}

for (const path of files) {
    const source = readFileSync(path, "utf8").replaceAll("\r\n", "\n");
    annotations(path, source);
    const hash = createHash("sha256").update(source).digest("hex");
    if (baseline[path] !== hash || process.argv.includes("--all")) targets.push(path);
}
console.log(`Lua: ${count} annotated functions in ${files.length} files`);
const format = files.filter(path => !path.endsWith("/extras/ghosts.lua") || targets.includes(path));
execFileSync(process.execPath, ["checks/node_modules/@johnnymorganz/stylua-bin/run.js", "--check", ...format],
    { stdio: "inherit" });
console.log(`StyLua: ${format.length} files passed. Selene/LuaLS targets: ${targets.length}`);

/** @param {string} command @returns {boolean} */
function available(command) {
    const result = spawnSync(command, ["--version"], { stdio: "inherit" });
    if (result.error) return missingTool(command, result.error);
    assert.equal(result.status, 0, command + " failed to start");
    return true;
}
/** @param {string} command @param {NodeJS.ErrnoException} error @returns {false} */
function missingTool(command, error) {
    assert(!process.env.CI, error);
    if (error.code !== "ENOENT") throw error;
    console.warn(command + " unavailable, skipped");
    return false;
}
if (available("selene") && targets.length) execFileSync("selene", targets, { stdio: "inherit" });
if (available("lua-language-server") && targets.length) {
    const temp = mkdtempSync(resolve("checks/workspace-"));
    const dir = join(temp, "project");
    try {
        const runtime = process.env.VIMRUNTIME || execFileSync("nvim",
            ["--clean", "--headless", "-c", "lua io.write(vim.env.VIMRUNTIME)", "-c", "qa"],
            { encoding: "utf8" }).trim();
        if (!existsSync(join(runtime, "lua/vim"))) throw Error("Missing Neovim runtime library");
        const config = JSON.parse(readFileSync(".luarc.json", "utf8"));
        // Keep checked modules out of the library so LuaLS sees each declaration once.
        const library = join(temp, "library");
        mkdirSync(dir);
        mkdirSync(library);
        config["workspace.library"] = [join(runtime, "lua"), library];
        writeFileSync(join(dir, ".luarc.json"), JSON.stringify(config));
        for (const path of files) {
            const checked = targets.includes(path);
            if (!checked && !path.startsWith(root + "/lua/")) continue;
            const file = checked ? join(dir, relative(root, path)) : join(library, relative(root + "/lua", path));
            mkdirSync(dirname(file), { recursive: true });
            writeFileSync(file, readFileSync(path));
        }
        // LuaLS on Windows needs an absolute executable path to start its diagnostic worker.
        const server = process.platform === "win32"
            ? execFileSync("where.exe", ["lua-language-server.exe"], { encoding: "utf8" }).split(/\r?\n/)[0]
            : "lua-language-server";
        execFileSync(server, ["--check=" + dir, "--checklevel=Warning", "--logpath=" + dir],
            { stdio: "inherit" });
    } finally {
        rmSync(temp, { recursive: true, force: true });
    }
}
