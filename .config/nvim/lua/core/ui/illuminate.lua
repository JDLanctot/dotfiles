local M = {
	{
		[1] = "RRethy/vim-illuminate",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			delay = 200,
			-- The legacy Treesitter locals provider fails on Neovim 0.12.
			providers = vim.fn.has("nvim-0.12") == 1 and { "lsp", "regex" } or nil,
			large_file_cutoff = 2000,
			large_file_overrides = {
				providers = { "lsp" },
			},
		},
		---@param _ table
		---@param opts table
		---@return nil
		config = function(_, opts)
			require("illuminate").configure(opts)
			---@return nil
			vim.keymap.set("n", "]]", function()
				require("illuminate").goto_next_reference()
			end, { desc = "Next Reference" })
			---@return nil
			vim.keymap.set("n", "[[", function()
				require("illuminate").goto_prev_reference()
			end, { desc = "Prev Reference" })
		end,
	},
}

return M
