local M = {
    {
        "RRethy/vim-illuminate",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            delay = 200,
            large_file_cutoff = 2000,
            large_file_overrides = {
                providers = { "lsp" },
            },
        },
        ---@param _ table
        ---@param opts table
        ---@return nil
        config = function(_, opts)
            require("illuminate").configure(opts)
            ---@return nil
            vim.keymap.set("n", "]]", function()
                require("illuminate").goto_next_reference()
            end, { desc = "Next Reference" })
            ---@return nil
            vim.keymap.set("n", "[[", function()
                require("illuminate").goto_prev_reference()
            end, { desc = "Prev Reference" })
        end,
    },
}

return M
