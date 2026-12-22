local M = {
	[1] = "neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		"folke/neodev.nvim",
		"williamboman/mason.nvim",
	},
}

---@param bufnr integer
---@return nil
local function lsp_keymaps(bufnr)
	local opts = { noremap = true, silent = true }
	local keymap = vim.api.nvim_buf_set_keymap
	keymap(bufnr, "n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", opts)
	keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
	keymap(bufnr, "n", "<leader>K", '<cmd>lua vim.lsp.buf.hover({ border = "rounded" })<CR>', opts)
	keymap(bufnr, "n", "gI", "<cmd>lua vim.lsp.buf.implementation()<CR>", opts)
	keymap(bufnr, "n", "gr", "<cmd>lua vim.lsp.buf.references()<CR>", opts)
	keymap(bufnr, "n", "gl", "<cmd>lua vim.diagnostic.open_float()<CR>", opts)
end

---@param client vim.lsp.Client
---@param bufnr integer
---@return nil
M.on_attach = function(client, bufnr)
	lsp_keymaps(bufnr)

	if client:supports_method("textDocument/inlayHint") then
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
	end

	-- Typescript specific settings
	if client.name == "ts_ls" then
		client.server_capabilities.documentFormattingProvider = false
	end

	-- Add navic attachment
	if client.server_capabilities.documentSymbolProvider then
		require("nvim-navic").attach(client, bufnr)
	end
end

---@return table
function M.common_capabilities()
	local capabilities = vim.lsp.protocol.make_client_capabilities()
	return require("blink.cmp").get_lsp_capabilities(capabilities)
end

---@return nil
M.toggle_inlay_hints = function()
	local bufnr = vim.api.nvim_get_current_buf()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
end

---@return nil
function M.config()
	local icons = require("toofaeded.icons")
	local diagnostic_config = {
		signs = {
			active = true,
			values = {
				{ name = "DiagnosticSignError", text = icons.diagnostics.Error },
				{ name = "DiagnosticSignWarn", text = icons.diagnostics.Warning },
				{ name = "DiagnosticSignHint", text = icons.diagnostics.Hint },
				{ name = "DiagnosticSignInfo", text = icons.diagnostics.Information },
			},
		},
		virtual_text = true,
		update_in_insert = true,
		underline = true,
		severity_sort = true,
		float = {
			focusable = true,
			style = "minimal",
			border = "rounded",
			source = "always",
			header = "",
			prefix = "",
		},
	}
	vim.diagnostic.config(diagnostic_config)

	for _, sign in ipairs(vim.tbl_get({ vim.diagnostic.config() }, "signs", "values") or {}) do
		vim.fn.sign_define(sign.name, { texthl = sign.name, text = sign.text, numhl = sign.name })
	end

	-- Global defaults for all servers (on_attach, capabilities)
	vim.lsp.config("*", {
		on_attach = M.on_attach,
		capabilities = M.common_capabilities(),
	})

	local servers = require("utils.servers")
	for _, server in pairs(servers) do
		local opts = {}

		if server == "lua_ls" then
			require("neodev").setup({})
		end

		if server == "pylsp" then
			opts.capabilities = M.common_capabilities()
			opts.capabilities.window = opts.capabilities.window or {}
			opts.capabilities.window.workDoneProgress = false
			opts.settings = {
				pylsp = {
					plugins = {
						pycodestyle = {
							ignore = { "W391" },
							maxLineLength = 100,
						},
					},
				},
			}
		end

		if server == "julials" then
			opts = vim.tbl_deep_extend("force", opts, require("lspconfig.julials"))
		end

		if not vim.tbl_isempty(opts) then
			vim.lsp.config(server, opts)
		end

		vim.lsp.enable(server)
	end
end

return M
