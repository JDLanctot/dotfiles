local M = {
	[1] = "anuvyklack/windows.nvim",
	cmd = { "WindowsMaximize", "WindowsMaximizeVertically", "WindowsMaximizeHorizontally", "WindowsEqualize" },
	dependencies = {
		"anuvyklack/middleclass",
	},
	---@return nil
	config = function()
		vim.o.winwidth = 10
		vim.o.winminwidth = 10
		vim.o.equalalways = false
		require("windows").setup({ autowidth = { enable = false }, animation = { enable = false } })
	end,
}

return M
