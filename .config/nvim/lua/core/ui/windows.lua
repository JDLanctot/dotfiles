local M = {
	"anuvyklack/windows.nvim",
	requires = {
		"anuvyklack/middleclass",
		"anuvyklack/animation.nvim",
	},
	---@return nil
	config = function()
		vim.o.winwidth = 10
		vim.o.winminwidth = 10
		vim.o.equalalways = false
		require("windows").setup()
	end,
}

return M
