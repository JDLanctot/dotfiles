local M = {
    "mbbill/undotree",
}

---@return nil
function M.config()
    vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)
end

return M
