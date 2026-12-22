local M = {
	[1] = "goolord/alpha-nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = vim.fn.argc() == 0 and "VimEnter" or nil,
	cmd = "Alpha",
	keys = { { [1] = "<leader>h", [2] = "<cmd>Alpha<CR>", desc = "Open dashboard" } },
}

---@return nil
function M.config()
	local alpha = require("alpha")
	local dashboard = require("alpha.themes.dashboard")
	local icons = require("toofaeded.icons")
	-- Fix: Import the ASCII art correctly
	local ascii_art = require("extras.ghosts")
	local total_plugins = require("lazy").stats().count

	---@return string
	local function footer()
		local datetime = os.date(" %d-%m-%Y   %H:%M:%S")
		local version = vim.version()
		local nvim_version_info = "   v" .. version.major .. "." .. version.minor .. "." .. version.patch

		return datetime .. "   " .. total_plugins .. " plugins" .. nvim_version_info
	end

	-- Fix: Use the correct reference to header
	dashboard.section.header.val = ascii_art.header.val
	-- Apply the highlight groups from your ASCII art
	dashboard.section.header.opts.hl = ascii_art.header.opts.hl

	-- Create buttons with proper shortcuts - no empty separators
	dashboard.section.buttons.val = {
		dashboard.button("e", "  " .. icons.ui.NewFile .. "  New file", ":ene <BAR> startinsert <CR>"),
		dashboard.button("SPC pf", "  " .. icons.ui.Search .. "  Find file", ":Telescope find_files<CR>"),
		dashboard.button("C-p", "  " .. icons.git.Repo .. "  Git files", ":Telescope git_files<CR>"),
		dashboard.button("SPC pb", "  " .. icons.ui.Tab .. "  Buffers", ":Telescope buffers<CR>"),
		dashboard.button("SPC bd", "  " .. icons.ui.Close .. "  Close buffer", ":bd<CR>"),
		dashboard.button("SPC ba", "  " .. icons.ui.BoldClose .. "  Close all buffers", ":%bd<CR>"),
		dashboard.button(
			"SPC ph",
			"  " .. icons.ui.History .. "  Recent projects",
			":Telescope neovim-project history<CR>"
		),
		dashboard.button(
			"SPC pd",
			"  " .. icons.ui.Search .. "  Discover projects",
			":Telescope neovim-project discover<CR>"
		),
		dashboard.button("SPC ps", "  " .. icons.ui.Search .. "  Find text", ":Telescope grep_string<CR>"),
		dashboard.button("C-g", "  " .. icons.ui.Tree .. "  File tree", ":NvimTreeToggle<CR>"),
		dashboard.button("SPC gg", "  " .. icons.git.Branch .. "  LazyGit", ":LazyGit<CR>"),
		dashboard.button("SPC gd", "  " .. icons.git.Diff .. "  Git diff", ":DiffviewOpen<CR>"),
		dashboard.button("SPC a", "  " .. icons.ui.Plus .. "  Add to harpoon", ""),
		dashboard.button("C-e", "  " .. icons.ui.Target .. "  Harpoon menu", ""),
		dashboard.button("SPC u", "  " .. icons.ui.History .. "  Undo tree", ":UndotreeToggle<CR>"),
		dashboard.button("SPC tt", "  " .. icons.ui.Bug .. "  Trouble toggle", ""),
		dashboard.button("SPC f", "  " .. icons.ui.Gear .. "  Format file", ""),
		dashboard.button("SPC t", "  " .. icons.ui.Code .. "  Terminal", ":ToggleTerm<CR>"),
		dashboard.button("q", "  " .. icons.ui.SignOut .. "  Quit NVIM", ":qa<CR>"),
	}

	-- Set footer
	dashboard.section.footer.val = footer()

	-- Set up highlight groups with purple theme (fallback colors)
	dashboard.section.buttons.opts.hl = "AlphaButtons"
	dashboard.section.footer.opts.hl = "AlphaFooter"

	-- Configure fallback colors (in case the ASCII art colors don't work)
	vim.api.nvim_set_hl(0, "AlphaHeader", { fg = "#a16be8" })
	vim.api.nvim_set_hl(0, "AlphaButtons", { fg = "#7c3aed" })
	vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = "#8b5cf6" })
	vim.api.nvim_set_hl(0, "AlphaFooter", { fg = "#6366f1" })

	-- Configure alpha with full width
	dashboard.opts.layout = {
		{ type = "padding", val = 2 },
		dashboard.section.header,
		{ type = "padding", val = 2 },
		dashboard.section.buttons,
		{ type = "padding", val = 1 },
		dashboard.section.footer,
	}
	dashboard.opts.opts.noautocmd = true
	dashboard.opts.opts.margin = 5 -- Reduce margins for wider display

	-- Disable folding on alpha buffer
	vim.cmd([[ autocmd FileType alpha setlocal nofoldenable ]])

	-- Send config to alpha
	alpha.setup(dashboard.opts)
	-- A lazy VimEnter handler may be registered after Alpha's own startup event.
	if vim.fn.argc() == 0 and #vim.api.nvim_list_uis() > 0 then
		---@return nil
		vim.schedule(function()
			if vim.bo.filetype == "" and vim.api.nvim_buf_get_name(0) == "" and not vim.bo.modified then
				alpha.start(true, dashboard.opts)
			end
		end)
	end
end

return M
