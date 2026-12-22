return {
	[1] = "LunarVim/breadcrumbs.nvim",
	event = "LspAttach",
	---@return nil
	config = function()
		local breadcrumbs = require("breadcrumbs")
		local render = breadcrumbs.get_winbar
		-- CursorHold must not replace Diffview's revision labels or merge controls.
		---@return nil
		breadcrumbs.get_winbar = function()
			if not vim.wo.diff and not vim.bo.filetype:match("^Diffview") then
				render()
			end
		end
		breadcrumbs.setup()
	end,
}
