local M = {
    {
        'echasnovski/mini.indentscope',
        ---@return nil
        config = function()
            require("mini.indentscope").setup()
        end
    }
}

return M

