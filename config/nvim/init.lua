-- Display
vim.opt.cursorline = true
vim.opt.number = true
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.wrap = false

-- Editing
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.mouse = "a"
vim.opt.shiftwidth = 4
vim.opt.smartindent = true
vim.opt.tabstop = 4
vim.opt.undofile = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Splits
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Keys
vim.g.mapleader = " "
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", "<leader>w", "<cmd>w<CR>")
vim.keymap.set("x", "<BS>", '"_d')
vim.keymap.set("x", "<Del>", '"_d')

-- Yank highlight
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() (vim.hl or vim.highlight).on_yank() end,
})

-- Colors
local hl = function(g, v) vim.api.nvim_set_hl(0, g, v) end
hl("CurSearch",    { fg = "#0d0d0d", bg = "#f5a623" })
hl("CursorLine",   { bg = "#161616" })
hl("CursorLineNr", { fg = "#f5a623", bold = true })
hl("IncSearch",    { fg = "#0d0d0d", bg = "#f5a623" })
hl("LineNr",       { fg = "#5a5a5a" })
hl("Normal",       { bg = "NONE" })
hl("NormalNC",     { bg = "NONE" })
hl("Pmenu",        { fg = "#e8e3dc", bg = "#161616" })
hl("PmenuSel",     { fg = "#0d0d0d", bg = "#f5a623" })
hl("Search",       { fg = "#0d0d0d", bg = "#f5a623" })
hl("SignColumn",   { bg = "NONE" })
hl("StatusLine",   { fg = "#e8e3dc", bg = "#161616" })
hl("StatusLineNC", { fg = "#5a5a5a", bg = "#0d0d0d" })
hl("Visual",       { bg = "#3a2a10" })
hl("WinSeparator", { fg = "#262626" })
