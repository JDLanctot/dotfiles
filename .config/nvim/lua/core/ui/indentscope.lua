local M = {
	{
		"echasnovski/mini.indentscope",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("mini.indentscope").setup()
		end,
	},
}

return M
