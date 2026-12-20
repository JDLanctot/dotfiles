local M = {
	{
		"rcarriga/nvim-notify",
		keys = {
			{
				"<leader>un",
				---@return nil
				function()
					require("notify").dismiss({ silent = true, pending = true })
				end,
				desc = "Dismiss all Notifications",
			},
		},
		opts = {
			timeout = 3000,
			---@return integer
			max_height = function()
				return math.floor(vim.o.lines * 0.75)
			end,
			---@return integer
			max_width = function()
				return math.floor(vim.o.columns * 0.75)
			end,
		},
	},
}

return M
