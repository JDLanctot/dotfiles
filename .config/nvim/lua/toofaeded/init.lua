require("toofaeded.remap")
require("toofaeded.set")
require("toofaeded.launch")

-- Spec the core plugins individually so we can choose to disable them
if vim.g.enable_copilot then
	spec("core.completion.copilot")
end
spec("core.completion.cmp")

spec("core.errors.trouble")

require("core.func.bigfile")
spec("core.func.matchup")
spec("core.func.middleclass")
spec("core.func.multiline")
if vim.g.enable_refactoring then
	spec("core.func.refactoring")
end
spec("core.func.rename")
spec("core.func.undotree")

spec("core.git.diffview")
-- spec("core.git.fugitive")
spec("core.git.gitsigns")
spec("core.git.lazygit")

spec("core.install.mason")

spec("core.lsp.fidget")
spec("core.lsp.lint")
spec("core.lsp.lsp")
spec("core.lsp.none-ls")

spec("core.navigation.harpoon")
spec("core.navigation.leap")
spec("core.navigation.nvim-navic")
spec("core.navigation.nvim-tree")
spec("core.navigation.telescope")

spec("core.syntax.comment")
spec("core.syntax.treesitter")

spec("core.terminal.toggleterm")

spec("core.ui.cloak")
spec("core.ui.colors")
-- spec("core.ui.cursor")
spec("core.ui.devicons")
spec("core.ui.dressing")
spec("core.ui.illuminate")
spec("core.ui.indentscope")
spec("core.ui.lualine")
-- spec("core.ui.scrollbar")
spec("core.ui.notify")
spec("core.ui.pairs")
spec("core.ui.whichkey")
spec("core.ui.popups")
spec("core.ui.windows")

-- Spec the core plugins individually so we can choose to disable them
spec("extras.breadcrumbs")
spec("extras.dashboard")
-- spec("extras.flash")
-- spec("extras.tabby")
spec("extras.schemastore")
-- spec("extras.zenmode")
spec("extras.vimtex")

-- Require the lazy after so it setups the spec'd plugins
require("core.install.lazy")
require("core.ui.flow").setup()
require("core.ui.tabs")

local augroup = vim.api.nvim_create_augroup
local TooFaededGroup = augroup("TooFaeded", {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup("HighlightYank", {})

-- selene: allow(unused_variable)
---@param name string
---@return nil
function R(name)
	require("plenary.reload").reload_module(name)
end

autocmd("TextYankPost", {
	group = yank_group,
	pattern = "*",
	---@return nil
	callback = function()
		vim.hl.on_yank({
			higroup = "IncSearch",
			timeout = 40,
		})
	end,
})

autocmd({ "BufWritePre" }, {
	group = TooFaededGroup,
	pattern = "*",
	---@param args vim.api.keyset.create_autocmd.callback_args
	---@return nil
	callback = function(args)
		if vim.wo.diff or not vim.bo[args.buf].modifiable or vim.bo[args.buf].readonly then
			return
		end

		vim.cmd([[keepjumps keeppatterns %s/\s\+$//e]])
	end,
})

autocmd("LspAttach", {
	group = TooFaededGroup,
	---@param e {buf:integer}
	---@return nil
	callback = function(e)
		local opts = { buffer = e.buf }

		---@return nil
		vim.keymap.set("n", "gd", function()
			vim.lsp.buf.definition()
		end, opts)
		---@return nil
		vim.keymap.set("n", "gr", function()
			vim.lsp.buf.references()
		end, opts)
		---@return nil
		vim.keymap.set("n", "<leader>K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, opts)
		---@return nil
		vim.keymap.set("n", "<leader>vws", function()
			vim.lsp.buf.workspace_symbol()
		end, opts)
		---@return nil
		vim.keymap.set("n", "<leader>vd", function()
			vim.diagnostic.open_float()
		end, opts)
		-- vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)
		-- vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)
		---@return nil
		vim.keymap.set("n", "<leader>vca", function()
			vim.lsp.buf.code_action()
		end, opts)
		---@return nil
		vim.keymap.set("n", "<leader>vrn", function()
			vim.lsp.buf.rename()
		end, opts)
	end,
})

vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
