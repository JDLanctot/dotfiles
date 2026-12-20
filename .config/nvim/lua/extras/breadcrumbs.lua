local M = {
  "LunarVim/breadcrumbs.nvim",
}

---@return nil
function M.config()
  require("breadcrumbs").setup()
end

return M
