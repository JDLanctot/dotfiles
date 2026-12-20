// @ts-check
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
    /** @param {any} node @returns {void} */
    function visit(node) {
        if (!node || typeof node !== "object") return;
        if (node.type === "FunctionDeclaration") {
            count++;
            const line = node.loc.start.line;
            const block = [];
            for (let i = line - 1; docs.has(i); i--) block.push(docs.get(i));
            const params = block.map(s => s.match(/^---@param\s+(\S+?)\??\s+\S/)?.[1]).filter(Boolean);
            const names = node.parameters.map(p => p.name ?? "...");
            if (seen.has(line) || !block.some(s => /^---@return\s+\S/.test(s)) ||
                params.length !== names.length || names.some(name => !params.includes(name))) {
                throw Error(path + ":" + line + ": expected @param for each argument and @return above " + lines[line - 1].trim());
            }
            seen.add(line);
        }
        Object.values(node).forEach(visit);
    }
    visit(tree);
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
    if (result.error && "code" in result.error && result.error.code === "ENOENT" && !process.env.CI) {
        console.warn(command + " unavailable, skipped");
        return false;
    }
    if (result.error) throw result.error;
    if (result.status !== 0) throw Error(command + " failed to start");
    return true;
}
if (available("selene") && targets.length) execFileSync("selene", targets, { stdio: "inherit" });
if (available("lua-language-server") && targets.length) {
    const dir = mkdtempSync(resolve("checks/workspace-"));
    try {
        const runtime = process.env.VIMRUNTIME || execFileSync("nvim",
            ["--clean", "--headless", "-c", "lua io.write(vim.env.VIMRUNTIME)", "-c", "qa"],
            { encoding: "utf8" }).trim();
        if (!existsSync(join(runtime, "lua/vim"))) throw Error("Missing Neovim runtime library");
        const config = JSON.parse(readFileSync(".luarc.json", "utf8"));
        config["workspace.library"] = [join(runtime, "lua"), resolve(root, "lua")];
        writeFileSync(join(dir, ".luarc.json"), JSON.stringify(config));
        for (const path of targets) {
            const file = join(dir, relative(root, path));
            mkdirSync(dirname(file), { recursive: true });
            writeFileSync(file, readFileSync(path));
        }
        execFileSync("lua-language-server", ["--check=" + dir, "--checklevel=Warning", "--logpath=" + dir],
            { stdio: "inherit" });
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
}
