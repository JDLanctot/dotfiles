vim.g.mapleader = " "
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex, { desc = "Browse directory (netrw)" })

vim.keymap.set("n", "<C-i>", "<C-i>")

-- Better window navigation
vim.keymap.set("n", "<m-h>", "<C-w>h")
vim.keymap.set("n", "<m-j>", "<C-w>j")
vim.keymap.set("n", "<m-k>", "<C-w>k")
vim.keymap.set("n", "<m-l>", "<C-w>l")
vim.keymap.set("n", "<m-tab>", "")

-- Move highlighted lines with proper indentation
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Better cursor movement
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "*", "*zzzv")
vim.keymap.set("n", "#", "#zzzv")
vim.keymap.set("n", "g*", "g*zzzv")
vim.keymap.set("n", "g#", "g#zzzv")

-- Stay in indent mode
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- greatest remap ever
vim.keymap.set("x", "<leader>p", [["_dP]])

-- next greatest remap ever : asbjornHaland
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- This is going to get me cancelled
vim.keymap.set("i", "<C-c>", "<Esc>")

vim.keymap.set("n", "Q", "<nop>")
-- vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
---@return nil
vim.keymap.set("n", "<leader>f", function()
	vim.lsp.buf.format()
end)

-- Jump to errors
vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

---@return nil
vim.keymap.set("n", "<leader>vpp", function()
	vim.cmd.edit(vim.fn.fnameescape(vim.fn.stdpath("config") .. "/lua/toofaeded/init.lua"))
end)
vim.keymap.set("n", "<leader>mr", "<cmd>CellularAutomaton make_it_rain<CR>")

---@return nil
vim.keymap.set("n", "<leader><leader>", function()
	vim.cmd("so")
end)

-- This is to keymap basic ctrl functions
vim.keymap.set("n", "<c-a>", "ggVG")
-- vim.keymap.set("n", "<c-v>", '"+p')

-- terminal remap
vim.keymap.set("n", "<leader>t", ":ToggleTerm<CR>")
vim.keymap.set("n", "<leader>th", ":ToggleTerm direction=horizontal<CR>")
vim.keymap.set("n", "<leader>tv", ":ToggleTerm direction=vertical<CR>")
vim.keymap.set("n", "<leader>tf", ":ToggleTerm direction=float<CR>")

-- vim.api.nvim_set_keymap('t', '<C-;>', '<C-\\><C-n>')

-- Keep Alt+hjkl for movement and Ctrl+h/t/n/s for Harpoon.
---@param lhs string
---@param rhs string|fun()
---@param desc string
---@return nil
local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end

map("<leader>-", "<cmd>split<CR>", "Split below")
map("<leader>|", "<cmd>vsplit<CR>", "Split right")
map("<C-Up>", "<cmd>resize +2<CR>", "Increase height")
map("<C-Down>", "<cmd>resize -2<CR>", "Decrease height")
map("<C-Left>", "<cmd>vertical resize -3<CR>", "Decrease width")
map("<C-Right>", "<cmd>vertical resize +3<CR>", "Increase width")
map("<leader>w=", "<C-w>=", "Balance splits")
map("<leader>wm", "<cmd>WindowsMaximize<CR>", "Maximize / restore split")
map("<leader>wc", "<cmd>close<CR>", "Close split")
map("<leader>wx", "<C-w>x", "Exchange splits")
map("<leader>wt", "<C-w>T", "Move split to new tab")
map("<leader><Tab><Tab>", "<cmd>tabnew<CR>", "New tab")
map("<leader><Tab>f", "<cmd>tab split<CR>", "Current file in a new tab")
map("<leader><Tab>]", "<cmd>tabnext<CR>", "Next tab")
map("<leader><Tab>[", "<cmd>tabprevious<CR>", "Previous tab")
map("<leader><Tab>d", "<cmd>tabclose<CR>", "Close tab")
map("<leader><Tab>o", "<cmd>tabonly<CR>", "Keep only this tab")
map("<leader>gf", "<cmd>DiffviewFileHistory %<CR>", "File history")
