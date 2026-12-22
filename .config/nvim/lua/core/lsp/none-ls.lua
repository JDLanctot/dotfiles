local M = {
	[1] = "nvimtools/none-ls.nvim",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
}

---@return nil
function M.config()
	local null_ls = require("null-ls")

	null_ls.setup({
		sources = {
			null_ls.builtins.formatting.stylua,
			-- Spelling matches otherwise outrank real identifiers in every language.
			null_ls.builtins.completion.spell.with({
				---@return boolean
				runtime_condition = function()
					return vim.wo.spell
				end,
			}),
		},
	})
end

return M
