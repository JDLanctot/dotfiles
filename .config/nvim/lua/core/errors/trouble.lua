local M = {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        -- your configuration comes here
        -- or leave it empty to use the default settings
        -- refer to the configuration section below
    },
}

---@return nil
function M.config()
    -- vim.keymap.set("n", "<leader>xq", "<cmd>TroubleToggle quickfix<cr>",
    --   {silent = true, noremap = true}
    -- )

    ---@return nil
    vim.keymap.set("n", "<leader>tt", function()
        require("trouble").toggle()
    end)

    ---@return nil
    vim.keymap.set("n", "<leader>tn", function()
        require("trouble").next({ skip_groups = true, jump = true })
    end)

    ---@return nil
    vim.keymap.set("n", "<leader>tp", function()
        require("trouble").previous({ skip_groups = true, jump = true })
    end)

end

return M
