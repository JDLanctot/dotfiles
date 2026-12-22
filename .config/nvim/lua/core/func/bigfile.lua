-- Large logs should not stop language servers or turn off syntax in other windows.
local group = vim.api.nvim_create_augroup("LargeFile", { clear = true })
vim.api.nvim_create_autocmd("BufReadPre", {
	group = group,
	---@param args vim.api.keyset.create_autocmd.callback_args
	---@return nil
	callback = function(args)
		if vim.fn.getfsize(args.file) <= 1024 * 1024 then
			return
		end
		vim.b[args.buf].large_file = true
		vim.b[args.buf].miniindentscope_disable = true
		vim.bo[args.buf].undofile = false
		vim.bo[args.buf].swapfile = false
		vim.opt_local.spell = false
		vim.opt_local.colorcolumn = ""
		vim.opt_local.signcolumn = "no"
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	---@param args vim.api.keyset.create_autocmd.callback_args
	---@return nil
	callback = function(args)
		if not vim.b[args.buf].large_file then
			return
		end
		---@return nil
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(args.buf) and vim.lsp.buf_is_attached(args.buf, args.data.client_id) then
				vim.lsp.buf_detach_client(args.buf, args.data.client_id)
			end
		end)
	end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	---@param args vim.api.keyset.create_autocmd.callback_args
	---@return nil
	callback = function(args)
		if not vim.b[args.buf].large_file then
			return
		end
		---@return nil
		vim.schedule(function()
			if not vim.api.nvim_buf_is_loaded(args.buf) then
				return
			end
			---@return nil
			vim.api.nvim_buf_call(args.buf, function()
				vim.bo.syntax = "OFF"
				vim.treesitter.stop(args.buf)
				if package.loaded.illuminate then
					require("illuminate").pause_buf()
				end
				if package.loaded.gitsigns then
					require("gitsigns").detach(args.buf)
				end
			end)
		end)
	end,
})
