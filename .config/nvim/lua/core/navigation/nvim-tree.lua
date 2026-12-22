local M = {
	[1] = "nvim-tree/nvim-tree.lua",
	version = "*",
	cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFindFile", "NvimTreeFocus" },
	keys = {
		{
			[1] = "<C-g>",
			---@return nil
			[2] = function()
				require("nvim-tree.api").tree.toggle({ focus = false })
			end,
			desc = "Toggle file tree",
		},
		{ [1] = "<leader>we", [2] = "<cmd>NvimTreeFocus<CR>", desc = "Focus file tree" },
	},
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
}

---@return nil
function M.config()
	local api = require("nvim-tree.api")

	---@param bufnr integer
	---@return nil
	local function my_on_attach(bufnr)
		---@param desc string
		---@return table
		local function opts(desc)
			return {
				desc = "nvim-tree: " .. desc,
				buffer = bufnr,
				noremap = true,
				silent = true,
				nowait = true,
			}
		end

		-- default mappings
		api.config.mappings.default_on_attach(bufnr)

		-- custom mappings
		vim.keymap.set("n", "<c-g>", api.tree.toggle, opts("Toggle"))
		vim.keymap.set("n", "?", api.tree.toggle_help, opts("Help"))
	end

	require("nvim-tree").setup({
		on_attach = my_on_attach,
		view = { width = 30 },
		renderer = { group_empty = true },
		update_focused_file = { enable = true, update_root = false },
		tab = { sync = { open = true, close = true, ignore = { "^Diffview", "^diffview://" } } },
		hijack_directories = { enable = false },
		disable_netrw = false,
		hijack_netrw = false, -- Collapsible navigator is gross for main nav
	})
end

return M
