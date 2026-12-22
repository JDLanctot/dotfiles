local function picker(name, opts)
	return function() require("telescope.builtin")[name](opts or {}) end
end

local T = {
	"nvim-telescope/telescope.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = "Telescope",
	keys = {
		{ "<leader>pf", picker("find_files"), desc = "Files" },
		{ "<C-p>", picker("git_files"), desc = "Git files" },
		{ "<leader>pws", picker("grep_string"), desc = "Search word" },
		{ "<leader>pWs", function()
			require("telescope.builtin").grep_string({ search = vim.fn.expand("<cWORD>") })
		end, desc = "Search WORD" },
		{ "<leader>ps", function()
			vim.ui.input({ prompt = "Grep" }, function(query)
				if query and query ~= "" then require("telescope.builtin").grep_string({ search = query }) end
			end)
		end, desc = "Search text" },
		{ "<leader>pl", picker("live_grep"), desc = "Live grep" },
		{ "<leader>pc", picker("git_status"), desc = "Changed files" },
		{ "<leader>pr", picker("resume"), desc = "Resume picker" },
		{ "<leader>vh", picker("help_tags"), desc = "Help tags" },
		{ "<leader>pb", picker("buffers", { sort_mru = true }), desc = "Buffers" },
		{ "<leader>pd", "<cmd>Telescope neovim-project discover<CR>", desc = "Discover projects" },
		{ "<leader>ph", "<cmd>Telescope neovim-project history<CR>", desc = "Recent projects" },
		{ "<leader>n", function()
			local telescope = require("telescope")
			telescope.load_extension("notify")
			telescope.extensions.notify.notify()
		end, desc = "Notification history" },
	},
	opts = {
		defaults = {
			sorting_strategy = "ascending",
			prompt_prefix = "   ",
			selection_caret = "▎ ",
			layout_strategy = "flex",
			layout_config = {
				flex = { flip_columns = 115, flip_lines = 32 },
				horizontal = { prompt_position = "top", width = 0.92, height = 0.85, preview_cutoff = 115 },
				vertical = { prompt_position = "top", width = 0.94, height = 0.9, preview_cutoff = 32 },
			},
		},
	},
}

local directories = require("utils.directories")

local C = {
	-- Telescope Project Directories
	"coffebar/neovim-project",
	opts = {
		projects = directories,
	},
	dependencies = {
		{ "nvim-lua/plenary.nvim" },
		{ "Shatur/neovim-session-manager" },
	},
	lazy = false,
	priority = 100,
}

function C.init()
	-- enable saving the state of plugins in the session
	vim.opt.sessionoptions:append("globals") -- save global variables that start with an uppercase letter and contain at least one lowercase letter.
end

return { T, C }
