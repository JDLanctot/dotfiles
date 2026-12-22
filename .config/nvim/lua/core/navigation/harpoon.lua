local M = {
	[1] = "theprimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
}

M.keys = {
	{
		[1] = "<leader>a",
		---@return nil
		[2] = function()
			require("harpoon"):list():add()
		end,
		desc = "Mark file",
	},
	{
		[1] = "<C-e>",
		---@return nil
		[2] = function()
			local harpoon = require("harpoon")
			harpoon.ui:toggle_quick_menu(harpoon:list())
		end,
		desc = "Harpoon menu",
	},
	{
		[1] = "<C-S-P>",
		---@return nil
		[2] = function()
			require("harpoon"):list():prev()
		end,
		desc = "Previous mark",
	},
	{
		[1] = "<C-S-N>",
		---@return nil
		[2] = function()
			require("harpoon"):list():next()
		end,
		desc = "Next mark",
	},
}
for i, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
	table.insert(M.keys, {
		[1] = key,
		---@return nil
		[2] = function()
			require("harpoon"):list():select(i)
		end,
		desc = "Harpoon " .. i,
	})
end

---@return nil
function M.config()
	require("harpoon"):setup()
end

return M
