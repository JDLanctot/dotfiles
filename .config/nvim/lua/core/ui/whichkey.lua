return {
	[1] = "folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		delay = 280,
		win = { border = "rounded" },
		spec = {
			{ [1] = "<leader>p", group = "Find" },
			{ [1] = "<leader>g", group = "Git review" },
			{ [1] = "<leader>c", group = "Conflicts" },
			{ [1] = "<leader>w", group = "Windows" },
			{ [1] = "<leader><Tab>", group = "Tabs" },
			{ [1] = "<leader>v", group = "Code" },
			{ [1] = "<leader>t", group = "Terminals and trouble" },
		},
	},
	keys = {
		{
			[1] = "<leader>?",
			---@return nil
			[2] = function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer shortcuts",
		},
	},
}
