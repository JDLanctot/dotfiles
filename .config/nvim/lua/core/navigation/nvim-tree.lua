local M = {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },
}

---@return nil
function M.config()
    local api = require 'nvim-tree.api'

    vim.keymap.set('n', '<c-g>', api.tree.toggle)

    ---@param bufnr integer
    ---@return nil
    local function my_on_attach(bufnr)
        ---@param desc string
        ---@return table
        local function opts(desc)
            return {
                desc = 'nvim-tree: ' .. desc,
                buffer = bufnr,
                noremap = true,
                silent = true,
                nowait = true,
            }
        end

        -- default mappings
        api.config.mappings.default_on_attach(bufnr)

        -- custom mappings
        vim.keymap.set('n', '<c-g>', api.tree.toggle, opts 'Toggle')
        vim.keymap.set('n', '?', api.tree.toggle_help, opts 'Help')
    end

    require('nvim-tree').setup {
        disable_netrw = false,
        hijack_netrw = false, -- Collapsible navigator is gross for main nav
    }
end

return M
