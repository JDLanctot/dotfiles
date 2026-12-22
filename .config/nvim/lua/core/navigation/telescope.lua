---@param name string
---@param opts? table
---@return fun()
local function picker(name, opts)
	---@return nil
	return function()
		require("telescope.builtin")[name](opts or {})
	end
end

local T = {
	[1] = "nvim-telescope/telescope.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = "Telescope",
	keys = {
		{ [1] = "<leader>pf", [2] = picker("find_files"), desc = "Files" },
		{ [1] = "<C-p>", [2] = picker("git_files"), desc = "Git files" },
		{ [1] = "<leader>pws", [2] = picker("grep_string"), desc = "Search word" },
		{
			[1] = "<leader>pWs",
			---@return nil
			[2] = function()
				require("telescope.builtin").grep_string({ search = vim.fn.expand("<cWORD>") })
			end,
			desc = "Search WORD",
		},
		{
			[1] = "<leader>ps",
			---@return nil
			[2] = function()
				---@param query string?
				---@return nil
				vim.ui.input({ prompt = "Grep" }, function(query)
					if query and query ~= "" then
						require("telescope.builtin").grep_string({ search = query })
					end
				end)
			end,
			desc = "Search text",
		},
		{ [1] = "<leader>pl", [2] = picker("live_grep"), desc = "Live grep" },
		{ [1] = "<leader>pc", [2] = picker("git_status"), desc = "Changed files" },
		{ [1] = "<leader>pr", [2] = picker("resume"), desc = "Resume picker" },
		{ [1] = "<leader>vh", [2] = picker("help_tags"), desc = "Help tags" },
		{ [1] = "<leader>pb", [2] = picker("buffers", { sort_mru = true }), desc = "Buffers" },
		{ [1] = "<leader>pd", [2] = "<cmd>Telescope neovim-project discover<CR>", desc = "Discover projects" },
		{ [1] = "<leader>ph", [2] = "<cmd>Telescope neovim-project history<CR>", desc = "Recent projects" },
		{
			[1] = "<leader>n",
			---@return nil
			[2] = function()
				local telescope = require("telescope")
				telescope.load_extension("notify")
				telescope.extensions.notify.notify()
			end,
			desc = "Notification history",
		},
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
	[1] = "coffebar/neovim-project",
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

---@return nil
function C.init()
	-- enable saving the state of plugins in the session
	vim.opt.sessionoptions:append("globals") -- save global variables that start with an uppercase letter and contain at least one lowercase letter.
end

return { T, C }
