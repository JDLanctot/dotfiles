local M = {
	[1] = "rose-pine/neovim",
	name = "rose-pine",
}

---@return nil
function M.config()
	require("rose-pine").setup({
		disable_background = true,
	})
	M.ColorMyPencils()
end

---@param color string?
---@return nil
function M.ColorMyPencils(color)
	color = color or "rose-pine"
	vim.cmd.colorscheme(color)
	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
end

-- Exported for the zen-mode callbacks.
-- selene: allow(global_usage)
_G.ColorMyPencils = M.ColorMyPencils

return M
