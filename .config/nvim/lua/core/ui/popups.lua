-- Use a floating command line without taking over search, LSP docs or completion.
return {
	[1] = "folke/noice.nvim",
	event = "VeryLazy",
	dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
	opts = {
		presets = { bottom_search = true },
		popupmenu = { enabled = false },
		cmdline = {
			format = {
				cmdline = { title = "", icon = " ", lang = false },
				help = { title = "" },
				lua = { title = "" },
				filter = { title = "" },
			},
		},
		messages = { enabled = false },
		lsp = {
			progress = { enabled = false },
			hover = { enabled = false },
			signature = { enabled = false },
		},
		views = {
			cmdline_popup = {
				position = { row = "22%", col = "50%" },
				size = { width = require("core.ui.flow").bar_percent .. "%", min_width = 1, height = "auto" },
				border = { style = "rounded", padding = { 0, 1 } },
				win_options = { winblend = 0 },
			},
		},
	},
}
