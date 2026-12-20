local M = {
  "nvim-tree/nvim-web-devicons",
  event = "VeryLazy",
}

---@return nil
function M.config()
  require "nvim-web-devicons"
end

return M
