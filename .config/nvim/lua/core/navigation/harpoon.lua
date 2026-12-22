local M = {
	"theprimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
}

M.keys = {
	{ "<leader>a", function() require("harpoon"):list():add() end, desc = "Mark file" },
	{ "<C-e>", function()
		local harpoon = require("harpoon")
		harpoon.ui:toggle_quick_menu(harpoon:list())
	end, desc = "Harpoon menu" },
	{ "<C-S-P>", function() require("harpoon"):list():prev() end, desc = "Previous mark" },
	{ "<C-S-N>", function() require("harpoon"):list():next() end, desc = "Next mark" },
}
for i, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
	table.insert(M.keys, { key, function() require("harpoon"):list():select(i) end, desc = "Harpoon " .. i })
end

function M.config()
	require("harpoon"):setup()
end

return M
