local theme = {
	fill = "TabLineFill",
	head = "TabLine",
	current_tab = "TabLineSel",
	tab = "TabLine",
	win = "TabLine",
	tail = "TabLine",
}

local open_tabs = {}

---@param tab table
---@return string
local tab_name = function(tab)
	local api = require("tabby.module.api")
	local cur_win = api.get_tab_current_win(tab.id)
	if api.is_float_win(cur_win) then
		return "[Floating]"
	end
	local current_bufnr = vim.fn.getwininfo(cur_win)[1].bufnr
	local current_bufinfo = vim.fn.getbufinfo(current_bufnr)[1]
	local current_buf_name = vim.fn.fnamemodify(current_bufinfo.name, ":t")

	if string.find(current_buf_name, "NvimTree") ~= nil then
		return "[File Explorer]"
	end

	if current_buf_name == "NeogitStatus" then
		return "[Neogit]"
	end

	if open_tabs[current_bufinfo.name] == nil then
		local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
		open_tabs[current_bufinfo.name] = project_name
	end

	if current_buf_name == "" then
		return "[Empty]"
	else
		if open_tabs[current_bufinfo.name] == nil then
			return current_buf_name
		end

		return open_tabs[current_bufinfo.name] .. ":" .. current_buf_name
	end
end

---@return nil
local tab_count = function()
	local num_tabs = #vim.api.nvim_list_tabpages()

	if num_tabs > 1 then
		local tabpage_number = tostring(vim.api.nvim_tabpage_get_number(0))
		return tabpage_number .. "/" .. tostring(num_tabs)
	end
end

return {
	[1] = "nanozuki/tabby.nvim",
	event = "VeryLazy",
	---@return nil
	config = function()
		---@param line table
		---@return table
		require("tabby.tabline").set(function(line)
			return {
				[1] = {
					{ [1] = " 󰓩  ", hl = theme.head },
					{ [1] = tab_count(), hl = theme.head },
					-- line.sep(" ", theme.head, theme.fill),
					line.sep(" ", theme.head, theme.fill),
				},
				---@param tab table
				---@return table
				[2] = line.tabs().foreach(function(tab)
					local hl = tab.is_current() and theme.current_tab or theme.tab
					return {
						-- line.sep("", hl, theme.fill),
						[1] = line.sep("", hl, theme.fill),
						[2] = tab.is_current() and "" or "",
						[3] = tab_name(tab),
						[4] = line.sep(" ", hl, theme.fill),
						hl = hl,
						margin = " ",
					}
				end),
				hl = theme.fill,
			}
		end, {
			buf_name = {
				mode = "unique",
			},
		})
	end,
}
