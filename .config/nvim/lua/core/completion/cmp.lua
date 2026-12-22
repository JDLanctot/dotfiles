local M = {
	[1] = "saghen/blink.cmp",
	version = "1.*",
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = {
		{ [1] = "saghen/blink.compat", version = "2.*", opts = {} },
		"hrsh7th/cmp-emoji",
		"hrsh7th/cmp-nvim-lua",
		{ [1] = "L3MON4D3/LuaSnip", dependencies = { "rafamadriz/friendly-snippets" } },
	},
}

---@return integer[]
local function visible_buffers()
	local visible = {}
	for _, buf in ipairs(vim.fn.tabpagebuflist()) do
		if vim.bo[buf].buftype == "" and not vim.b[buf].large_file then
			visible[buf] = true
		end
	end
	return vim.tbl_keys(visible)
end

-- Keep results under the entire Noice bar as the argument being typed changes.
---@return integer
local function command_width()
	return math.floor(vim.o.columns * require("core.ui.flow").bar_percent / 100)
end

---@return integer[]
local function command_position()
	local pos = vim.g.ui_cmdline_pos
	if not pos then
		return { vim.o.lines - math.max(vim.o.cmdheight, 1), 0 }
	end
	if vim.fn.getcmdtype() ~= ":" then
		return { pos[1] - 1, pos[2] }
	end
	local ctx = require("blink.cmp").get_context()
	-- Account for the bar border and padding, then Blink’s icon and gap.
	local left = math.max(0, math.floor((vim.o.columns - command_width() - 4) / 2))
	return { pos[1], left + 3 - (ctx and ctx.bounds.start_col or 1) }
end

---@return nil
function M.config()
	local loader = require("luasnip.loaders.from_vscode")
	loader.lazy_load()
	loader.load({ paths = { vim.fn.stdpath("config") .. "/lua/snippets" } })

	local sources = { "lsp", "path", "snippets", "buffer", "emoji" }
	if vim.g.enable_copilot then
		table.insert(sources, "copilot")
	end
	local keys = {
		["<C-j>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<Up>"] = { "select_prev", "fallback" },
		["<C-y>"] = { "select_and_accept", "fallback" },
		["<C-e>"] = { "cancel", "fallback" },
		["<C-Space>"] = { "show", "show_documentation", "hide_documentation", "fallback" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
	}
	require("blink.cmp").setup({
		keymap = vim.tbl_extend("force", keys, {
			preset = "default",
			["<C-l>"] = {
				"select_next",
				---@return boolean?
				function()
					local snip = require("luasnip")
					if snip.expandable() then
						snip.expand()
						return true
					end
				end,
				"snippet_forward",
				"fallback",
			},
			["<C-h>"] = {
				"select_prev",
				"snippet_backward",
				---@param cmp table
				---@return boolean?
				function(cmp)
					if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/signatureHelp" }) > 0 then
						cmp.show_signature()
						return true
					end
				end,
				"fallback",
			},
		}),
		fuzzy = { implementation = "prefer_rust" },
		snippets = { preset = "luasnip" },
		sources = {
			default = sources,
			per_filetype = { lua = { inherit_defaults = true, [1] = "nvim_lua" } },
			providers = {
				buffer = { min_keyword_length = 3, max_items = 8, opts = { get_bufnrs = visible_buffers } },
				emoji = { name = "emoji", module = "blink.compat.source", min_keyword_length = 3, max_items = 3 },
				nvim_lua = { name = "nvim_lua", module = "blink.compat.source" },
				copilot = { name = "copilot", module = "blink.compat.source", async = true },
			},
		},
		completion = {
			list = { selection = { preselect = false, auto_insert = false } },
			menu = {
				border = "rounded",
				max_height = 10,
				cmdline_position = command_position,
				draw = {
					columns = { { "kind_icon" }, { [1] = "label", [2] = "label_description", gap = 1 }, { "kind" } },
					components = {
						label = {
							width = { fill = true, max = math.huge },
							---@param ctx table
							---@return string
							text = function(ctx)
								local command = vim.fn.getcmdtype() == ":"
								local width = command and command_width() - 2 or 60
								local label = command and ctx.label or ctx.label .. ctx.label_detail
								local length = vim.fn.strdisplaywidth(label)
								if length > width then
									return vim.fn.strcharpart(label, 0, width - 1) .. "…"
								end
								return command and label .. string.rep(" ", width - length) or label
							end,
						},
					},
				},
			},
			documentation = {
				auto_show = true,
				auto_show_delay_ms = 160,
				window = { border = "rounded", max_width = 68, max_height = 16 },
			},
		},
		signature = {
			enabled = true,
			trigger = { show_on_accept = true },
			window = { border = "rounded", max_width = 72 },
		},
		cmdline = {
			keymap = vim.tbl_extend("force", keys, { preset = "cmdline" }),
			completion = {
				list = { selection = { preselect = false, auto_insert = true } },
				menu = { auto_show = true, draw = { columns = { { "kind_icon" }, { "label" } } } },
				ghost_text = { enabled = false },
			},
		},
	})
end

return M
