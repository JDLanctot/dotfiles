local M = {
	[1] = "nvimtools/none-ls.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
}

---@return nil
function M.config()
	local null_ls = require("null-ls")

	local formatting = null_ls.builtins.formatting

	null_ls.setup({
		debug = false,
		sources = {
			formatting.stylua,
			null_ls.builtins.completion.spell,
		},
	})
end

return M
