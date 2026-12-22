return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		delay = 280,
		win = { border = "rounded" },
		spec = {
			{ "<leader>p", group = "Find" },
			{ "<leader>g", group = "Git review" },
			{ "<leader>c", group = "Conflicts" },
			{ "<leader>w", group = "Windows" },
			{ "<leader><Tab>", group = "Tabs" },
			{ "<leader>v", group = "Code" },
			{ "<leader>t", group = "Terminals and trouble" },
		},
	},
	keys = {
		{ "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer shortcuts" },
	},
}
