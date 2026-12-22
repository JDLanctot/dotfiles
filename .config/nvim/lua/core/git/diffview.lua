-- Review in a separate tab. Keep the working buffer editable and never stage on save.
---@return integer?
local function result_window()
	local view = require("diffview.lib").get_current_view()
	if not (view and view.cur_layout) then
		return
	end
	local main = view.cur_layout:get_main_win()
	if main and vim.api.nvim_win_is_valid(main.id) then
		vim.api.nvim_set_current_win(main.id)
		return main.id
	end
end

---@param choice string
---@return fun()
local function resolve(choice)
	---@return nil
	return function()
		local win = result_window()
		if not win then
			return
		end
		local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
		local _, conflict = require("diffview.vcs.utils").parse_conflicts(lines, win)
		if
			not (
				conflict
				and conflict.ours.first
				and conflict.theirs.first
				and conflict.theirs.last
				and lines[conflict.last]:match("^>>>>>>>")
			)
		then
			vim.notify("Move to a conflict with ]x or [x first", vim.log.levels.INFO)
			return
		end
		if choice == "both" then
			-- Diffview's "all" also includes the ancestor in diff3-style conflicts.
			local both = vim.list_extend(vim.deepcopy(conflict.ours.content or {}), conflict.theirs.content or {})
			vim.api.nvim_buf_set_lines(0, conflict.first - 1, conflict.last, false, both)
		else
			require("diffview.actions").conflict_choose(choice)()
		end
		vim.api.nvim_win_set_cursor(win, { math.min(conflict.first, vim.api.nvim_buf_line_count(0)), 0 })
	end
end

-- The winbar and keyboard use the same one-conflict operations.
---@return string
local function result_bar()
	local parts = { " RESULT %m " }
	for i, item in ipairs({ "Ours", "Theirs", "Both" }) do
		table.insert(parts, "%" .. i .. "@v:lua.ReviewConflict@%#Special# " .. item .. " %*%T")
	end
	return table.concat(parts, "│") .. "  ]x [x  ·  <Space>cm  ·  :w save"
end

---@return nil
local function choose()
	local choices = {
		{ "Keep ours", "ours" },
		{ "Keep theirs", "theirs" },
		{ "Keep both (ours then theirs)", "both" },
		{ "Edit result manually" },
	}
	vim.ui.select(choices, {
		prompt = "Resolve current conflict",
		---@param item table
		---@return string
		format_item = function(item)
			return item[1]
		end,
		---@param item table
		---@return nil
	}, function(item)
		if not item then
			return
		end
		if item[2] then
			resolve(item[2])()
		else
			result_window()
		end
	end)
end

return {
	[1] = "sindrets/diffview.nvim",
	cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
	keys = {
		{ [1] = "<leader>gd", [2] = "<cmd>DiffviewOpen<CR>", desc = "Review working changes" },
		{ [1] = "<leader>gi", [2] = "<cmd>DiffviewOpen --cached<CR>", desc = "Review staged changes" },
		{ [1] = "<leader>gl", [2] = "<cmd>DiffviewOpen HEAD~1..HEAD<CR>", desc = "Review last commit" },
	},
	---@return table
	opts = function()
		local actions = require("diffview.actions")
		-- selene: allow(global_usage)
		---@param index integer
		---@param _ integer
		---@param button string
		---@return nil
		_G.ReviewConflict = function(index, _, button)
			local choice = ({ "ours", "theirs", "both" })[index]
			if button == "l" and choice then
				resolve(choice)()
			end
		end
		local navigation = {
			{ "n", "<leader>gdc", "<cmd>DiffviewClose<CR>", { desc = "Close review" } },
			{ "n", "<C-g>", actions.toggle_files, { desc = "Toggle changed files" } },
			{ "n", "]f", actions.select_next_entry, { desc = "Next changed file" } },
			{ "n", "[f", actions.select_prev_entry, { desc = "Previous changed file" } },
			{ "n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "Close review" } },
			{ "n", "<leader>gw", actions.cycle_layout, { desc = "Cycle diff layout" } },
		}
		return {
			enhanced_diff_hl = true,
			view = {
				default = { layout = "diff2_horizontal", winbar_info = true },
				file_history = { layout = "diff2_horizontal", winbar_info = true },
				merge_tool = { layout = "diff3_mixed", winbar_info = true },
			},
			file_panel = {
				listing_style = "list",
				win_config = { position = "left", width = math.min(38, math.max(22, math.floor(vim.o.columns * 0.23))) },
			},
			hooks = {
				---@param _ integer
				---@param win integer
				---@param ctx table
				---@return nil
				diff_buf_win_enter = function(_, win, ctx)
					local wo = vim.wo[win]
					wo.relativenumber = false
					wo.colorcolumn = ""
					wo.wrap = false
					if ctx.symbol == "b" and ctx.layout_name:match("^diff[34]") then
						wo.winbar = result_bar()
					end
				end,
			},
			keymaps = {
				view = navigation,
				file_history_panel = vim.deepcopy(navigation),
				file_panel = vim.list_extend(vim.deepcopy(navigation), {
					{ "n", "<CR>", actions.focus_entry, { desc = "Open and focus diff" } },
					{ "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close review" } },
				}),
				diff3 = {
					{ "n", "<leader>cm", choose, { desc = "Choose resolution" } },
					{ "n", "<leader>co", resolve("ours"), { desc = "Keep ours" } },
					{ "n", "<leader>ct", resolve("theirs"), { desc = "Keep theirs" } },
					{ "n", "<leader>cj", resolve("both"), { desc = "Keep both without ancestor" } },
					{ "n", "<leader>cr", result_window, { desc = "Focus editable result" } },
				},
			},
		}
	end,
}
