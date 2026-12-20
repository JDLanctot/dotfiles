-- Deprecated - Moved to snacks.nvim
local M = {
    {
        "stevearc/dressing.nvim",
        lazy = true,
        ---@return nil
        init = function()
            ---@param ... any
            ---@return nil
            vim.ui.select = function(...)
                require("lazy").load({ plugins = { "dressing.nvim" } })
                return vim.ui.select(...)
            end
            ---@param ... any
            ---@return nil
            vim.ui.input = function(...)
                require("lazy").load({ plugins = { "dressing.nvim" } })
                return vim.ui.input(...)
            end
        end,
    },
}

return M
