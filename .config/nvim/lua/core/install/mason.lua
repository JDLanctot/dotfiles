local M = {
	[1] = "williamboman/mason.nvim",
	event = { "BufReadPre", "BufNewFile" },
	cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonToolsInstall" },
	dependencies = {
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},
}

---@return nil
function M.config()
	require("mason").setup({
		ui = {
			icons = require("toofaeded.icons").for_mason,
			border = "rounded",
		},
	})
	require("mason-lspconfig").setup({
		ensure_installed = require("utils.servers"),
		automatic_enable = false,
	})

	require("mason-tool-installer").setup({
		ensure_installed = require("utils.linters"),
	})
end

return M
