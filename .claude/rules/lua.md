---
paths:
  - "**/nvim/**/*.lua"
  - "**/nvim/lazy-lock.json"
---
Trace init.lua, toofaeded and the spec registry in load order. Register specs before lazy.setup. Match the installed Neovim API, utils.servers and vim.lsp.config/enable. Give filetype mappings descriptions and buffer scope. Group autocmds for safe reloads and isolate platform overrides. Review lock changes separately.

Use LuaLS annotations for every function, including callbacks. Put one ---@param per argument (including ...) and ---@return above the declaration. Use nil when no value is returned. Keep each declaration on a separate line.

From checks/ run `npm ci --ignore-scripts` then `npm run check`. The parser checks all Lua. StyLua checks all except the unchanged ghosts artwork. Selene and LuaLS check new and modified files against checks/lua-baseline.json and are mandatory in CI. Run `npm run check -- --all` to include legacy files. Remove baseline entries as files pass. Never refresh hashes to silence failures. Use the worktree only, never a live Neovim configuration.
