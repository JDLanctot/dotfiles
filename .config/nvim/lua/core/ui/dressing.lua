local M = {
	{
		[1] = "stevearc/dressing.nvim",
		lazy = true,
		opts = {
			input = {
				relative = "editor",
				border = "rounded",
				preferred_width = 58,
				win_options = { winblend = 0 },
			},
			select = {
				backend = { "builtin" },
				builtin = {
					border = "rounded",
					min_width = { 42, 0.8 },
					win_options = { winblend = 0, winhighlight = "CursorLine:FlowSelection" },
				},
			},
		},
		---@return nil
		init = function()
			---@param ... any
			---@return nil
			---@diagnostic disable-next-line: duplicate-set-field -- Lazy proxy for Neovim's built-in UI.
			vim.ui.select = function(...)
				require("lazy").load({ plugins = { "dressing.nvim" } })
				return vim.ui.select(...)
			end
			---@param ... any
			---@return nil
			---@diagnostic disable-next-line: duplicate-set-field -- Lazy proxy for Neovim's built-in UI.
			vim.ui.input = function(...)
				require("lazy").load({ plugins = { "dressing.nvim" } })
				return vim.ui.input(...)
			end
		end,
	},
}

return M
