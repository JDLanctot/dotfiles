vim.opt.guicursor = ""

vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
local path_sep = string.sub(package.config, 1, 1) -- This will be '\\' on Windows and '/' on Unix-like systems
local home = os.getenv("HOME") or os.getenv("USERPROFILE")
local undodir = home .. path_sep .. ".vim" .. path_sep .. "undodir"
vim.opt.undodir = undodir
vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.opt.colorcolumn = "100"

vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.showtabline = 1
vim.opt.pumheight = 12
vim.opt.timeoutlen = 500
vim.opt.diffopt:remove("algorithm:myers")
vim.opt.diffopt:append({ "algorithm:histogram", "indent-heuristic", "linematch:60" })
