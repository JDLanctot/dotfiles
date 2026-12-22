local M = {
	"rose-pine/neovim",
	priority = 1000,
	name = "rose-pine",
}

function M.config()
	-- vim.cmd('colorscheme rose-pine')
	require("rose-pine").setup({
		disable_background = true,
	})
	ColorMyPencils()
end

function ColorMyPencils(color)
	color = color or "rose-pine"
	vim.cmd.colorscheme(color)
	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
end

return M
