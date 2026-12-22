local M = {
	{
		[1] = "echasnovski/mini.indentscope",
		event = { "BufReadPost", "BufNewFile" },
		---@return nil
		config = function()
			require("mini.indentscope").setup()
		end,
	},
}

return M
