local M = {
    {
        "RRethy/vim-illuminate",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            delay = 200,
			-- The legacy Treesitter locals provider fails on Neovim 0.12.
			providers = vim.fn.has("nvim-0.12") == 1 and { "lsp", "regex" } or nil,
            large_file_cutoff = 2000,
            large_file_overrides = {
                providers = { "lsp" },
            },
        },
        config = function(_, opts)
            require("illuminate").configure(opts)
            vim.keymap.set("n", "]]", function()
                require("illuminate").goto_next_reference()
            end, { desc = "Next Reference" })
            vim.keymap.set("n", "[[", function()
                require("illuminate").goto_prev_reference()
            end, { desc = "Prev Reference" })
        end,
    },
}

return M
