vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.numberwidth = 3
opt.cursorline = true
opt.cursorlineopt = "both"
opt.signcolumn = "auto"
opt.scrolloff = 5
opt.sidescrolloff = 5
opt.wrap = false
opt.breakindent = true
opt.mouse = "a"
opt.splitright = true
opt.splitbelow = true
opt.showmode = false
opt.showtabline = 1
opt.laststatus = 3
opt.termguicolors = true
opt.background = "dark"

opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.undofile = true
local undo_dir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undo_dir, "p", 448)
opt.undodir = undo_dir

vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 0
vim.g.netrw_browse_split = 0
vim.g.netrw_winsize = 25

vim.cmd.colorscheme("habamax")
local c = {
  bg = "#191a1c",
  surface = "#232529",
  border = "#3b3e44",
  fg = "#e2e4e7",
  muted = "#a3a8af",
  dim = "#777c85",
  blue = "#82b4f8",
  lightblue = "#9bc7ff",
  green = "#a6c49c",
  yellow = "#e0bb80",
  red = "#ef8585",
  selection = "#303e50",
}

local highlights = {
  Normal = { fg = c.fg, bg = "NONE" },
  NormalNC = { fg = c.fg, bg = "NONE" },
  EndOfBuffer = { fg = c.bg, bg = "NONE" },
  SignColumn = { bg = "NONE" },
  LineNr = { fg = c.dim, bg = "NONE" },
  CursorLine = { bg = c.surface },
  CursorLineNr = { fg = c.blue, bg = c.surface, bold = true },
  WinSeparator = { fg = c.border, bg = "NONE" },
  Visual = { bg = c.selection, fg = c.fg },
  Search = { fg = c.bg, bg = c.yellow },
  IncSearch = { fg = c.bg, bg = c.blue, bold = true },
  CurSearch = { fg = c.bg, bg = c.blue },
  MatchParen = { fg = c.lightblue, bold = true, underline = true },
  NormalFloat = { fg = c.fg, bg = c.surface },
  FloatBorder = { fg = c.border, bg = c.surface },
  Pmenu = { fg = c.fg, bg = c.surface },
  PmenuSel = { fg = c.fg, bg = c.selection },
  PmenuSbar = { bg = c.surface },
  PmenuThumb = { bg = c.muted },
  StatusLine = { fg = c.fg, bg = c.surface },
  StatusLineNC = { fg = c.muted, bg = c.bg },
  TabLine = { fg = c.muted, bg = c.surface },
  TabLineSel = { fg = c.blue, bg = c.surface, bold = true },
  TabLineFill = { bg = c.bg },
  Comment = { fg = c.dim, italic = true },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.yellow },
  Boolean = { fg = c.yellow },
  Constant = { fg = c.yellow },
  Identifier = { fg = c.fg },
  Function = { fg = c.lightblue },
  Statement = { fg = c.blue, bold = true },
  Keyword = { fg = c.blue },
  Type = { fg = c.lightblue },
  PreProc = { fg = c.muted },
  Special = { fg = c.lightblue },
  Operator = { fg = c.muted },
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.yellow },
  DiagnosticInfo = { fg = c.lightblue },
  DiagnosticHint = { fg = c.muted },
  ErrorMsg = { fg = c.red, bold = true },
  WarningMsg = { fg = c.yellow },
  CharcoalNormal = { fg = c.bg, bg = c.blue, bold = true },
  CharcoalInsert = { fg = c.bg, bg = c.green, bold = true },
  CharcoalVisual = { fg = c.bg, bg = c.lightblue, bold = true },
  CharcoalCommand = { fg = c.bg, bg = c.yellow, bold = true },
  CharcoalMuted = { fg = c.muted, bg = c.surface },
  CharcoalModified = { fg = c.blue, bg = c.surface },
}

for group, style in pairs(highlights) do
  vim.api.nvim_set_hl(0, group, style)
end

local modes = {
  n = { "NORMAL", "CharcoalNormal" },
  i = { "INSERT", "CharcoalInsert" },
  v = { "VISUAL", "CharcoalVisual" },
  V = { "V-LINE", "CharcoalVisual" },
  ["\022"] = { "V-BLOCK", "CharcoalVisual" },
  s = { "SELECT", "CharcoalVisual" },
  S = { "SELECT", "CharcoalVisual" },
  ["\019"] = { "SELECT", "CharcoalVisual" },
  R = { "REPLACE", "CharcoalCommand" },
  c = { "COMMAND", "CharcoalCommand" },
  t = { "TERMINAL", "CharcoalNormal" },
}

function _G.CharcoalStatusline()
  local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)]
    or { "NORMAL", "CharcoalNormal" }
  return "%#" .. mode[2] .. "# " .. mode[1] .. " "
    .. "%#StatusLine#  󰈔 %<%f"
    .. "%#CharcoalModified# %m"
    .. "%#CharcoalMuted#%r"
    .. "%#StatusLine#%="
    .. "%#CharcoalMuted# %y  %l:%c  %p%% "
end

opt.statusline = "%!v:lua.CharcoalStatusline()"

local map = vim.keymap.set
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Salvar" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Fechar janela" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Explorar arquivos" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Limpar destaque da busca" })
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copiar para o sistema" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Colar do sistema" })
map("x", "<", "<gv", { desc = "Recuar seleção" })
map("x", ">", ">gv", { desc = "Indentar seleção" })

local prose = vim.api.nvim_create_augroup("CharcoalProse", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = prose,
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})
