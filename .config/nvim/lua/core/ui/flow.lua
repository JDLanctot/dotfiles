-- Mirror the Flow Launcher rosepine.xaml palette on floating surfaces only.
local M = { bar_percent = 52 }

---@return nil
local function apply()
	local bg, rose, text = "#191724", "#ebbcba", "#d2d8e5"
	---@param groups string
	---@param attrs vim.api.keyset.highlight
	---@return nil
	local function paint(groups, attrs)
		for group in groups:gmatch("%S+") do
			vim.api.nvim_set_hl(0, group, attrs)
		end
	end
	paint(
		"NormalFloat TelescopeNormal NoiceCmdlinePopup BlinkCmpMenu BlinkCmpDoc BlinkCmpSignatureHelp",
		{ bg = bg, fg = text }
	)
	paint(
		"FloatBorder TelescopeBorder NoiceCmdlinePopupBorder BlinkCmpMenuBorder BlinkCmpDocBorder BlinkCmpSignatureHelpBorder",
		{ bg = bg, fg = rose }
	)
	paint(
		"FlowSelection TelescopeSelection BlinkCmpMenuSelection PmenuSel TabLineSel",
		{ bg = "#584850", fg = text, bold = true }
	)
	paint("NoiceCmdlineIcon FloatTitle", { fg = "#9ccfd8", bg = bg })
	paint("BlinkCmpLabel", { fg = text })
	paint("TelescopeMatching BlinkCmpLabelMatch BlinkCmpSignatureHelpActiveParameter", { fg = "#f6c177", bold = true })
	paint("BlinkCmpLabelDescription BlinkCmpSource BlinkCmpKind", { fg = "#908caa" })
	paint("TabLine", { bg = "#1f1d2e", fg = "#908caa" })
	paint("TabLineFill", { bg = bg })
end

---@return nil
function M.setup()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("FlowSurfaces", { clear = true }),
		callback = apply,
	})
	apply()
end

return M
