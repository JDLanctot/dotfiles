-- One entry per workspace. Keep sidebars and floating windows out of tab labels.
local api = vim.api
---@param tab integer
---@return string
local function label(tab)
	local active = api.nvim_tabpage_get_win(tab)
	local name, modified
	for _, win in ipairs(api.nvim_tabpage_list_wins(tab)) do
		local buf = api.nvim_win_get_buf(win)
		local ft = vim.bo[buf].filetype
		if ft:match("^Diffview") then
			return "Git review"
		end
		if ft ~= "NvimTree" and api.nvim_win_get_config(win).relative == "" then
			modified = modified or vim.bo[buf].modified
			if not name or win == active then
				name = vim.fn.fnamemodify(api.nvim_buf_get_name(buf), ":t")
				if name == "" then
					name = ft ~= "" and ft or "New"
				end
			end
		end
	end
	return (name or "Files"):gsub("%%", "%%%%") .. (modified and " ●" or "")
end

-- selene: allow(global_usage)
---@return string
function _G.TooFaededTabs()
	local tabs = {}
	for i, tab in ipairs(api.nvim_list_tabpages()) do
		local hl = tab == api.nvim_get_current_tabpage() and "TabLineSel" or "TabLine"
		tabs[i] = ("%%#%s#%%%dT  %d  %s  %%T"):format(hl, i, i, label(tab))
	end
	return table.concat(tabs) .. "%#TabLineFill#%="
end

vim.o.tabline = "%!v:lua.TooFaededTabs()"
