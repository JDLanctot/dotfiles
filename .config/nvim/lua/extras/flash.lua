local M = {
  'folke/flash.nvim',
  event = 'VeryLazy',
  opts = {},
  keys = {
    {
      's',
      mode = { 'n', 'x', 'o' },
      ---@return nil
      function()
        require('flash').jump()
      end,
      desc = 'Flash',
    },
    {
      'S',
      mode = { 'n', 'x', 'o' },
      ---@return nil
      function()
        require('flash').treesitter()
      end,
      desc = 'Flash Treesitter',
    },
  },
}

return M
