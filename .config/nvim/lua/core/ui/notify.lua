local M = {
	{
		[1] = "rcarriga/nvim-notify",
		keys = {
			{
				[1] = "<leader>un",
				---@return nil
				[2] = function()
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
		---@param _ table
		---@param opts table
		---@return nil
		config = function(_, opts)
			require("notify").setup(opts)
		end,
	},
}

return M
