local opt = vim.opt

-- -----------------------------------------------------------------------------
-- Colour scheme: Aura Dracula Spirit (Soft), my VS Code theme, with two changes:
--   * pure black background (#000000), to match Ghostty
--   * the theme's purple accent is swapped for blue
-- To try other colours, change the values in `c` and reopen Neovim.
-- -----------------------------------------------------------------------------
local c = {
  bg        = "#000000",
  bg_float  = "#0c0c12", -- popups and floating windows
  bg_line   = "#111118", -- the line the cursor is on
  selection = "#283457",
  fg        = "#edecee",
  line_nr   = "#3b4261",
  comment   = "#565f89",
  accent    = "#7aa2f7", -- keywords, tags, cursor (purple #a277ff in VS Code)
  green     = "#61ffca", -- strings, numbers, constants
  orange    = "#ffca85", -- functions
  cyan      = "#82e2ff", -- types and classes
  red       = "#ff6767", -- errors
  loop      = "#f7768e", -- loops, imports, async/await, special values
  cursor    = "#1ae5cc", -- teal, like Hyprland's active window border
}

local highlights = {
  -- Editor
  Normal       = { fg = c.fg, bg = c.bg },
  NormalFloat  = { fg = c.fg, bg = c.bg_float },
  FloatBorder  = { fg = c.line_nr, bg = c.bg_float },
  Cursor       = { fg = c.bg, bg = c.cursor },
  CursorLine   = { bg = c.bg_line },
  CursorLineNr = { fg = c.accent, bold = true },
  LineNr       = { fg = c.line_nr },
  SignColumn   = { bg = c.bg },
  Visual       = { bg = c.selection },
  Search       = { fg = c.bg, bg = c.orange },
  IncSearch    = { fg = c.bg, bg = c.accent },
  CurSearch    = { fg = c.bg, bg = c.accent },
  MatchParen   = { fg = c.accent, bold = true, underline = true },
  NonText      = { fg = c.line_nr },
  Whitespace   = { fg = c.line_nr },
  WinSeparator = { fg = c.line_nr },
  StatusLine   = { fg = c.fg, bg = c.bg_float },
  StatusLineNC = { fg = c.comment, bg = c.bg },
  Pmenu        = { fg = c.fg, bg = c.bg_float },
  PmenuSel     = { fg = c.bg, bg = c.accent },
  Title        = { fg = c.accent, bold = true },
  Directory    = { fg = c.accent },
  ErrorMsg     = { fg = c.red },
  WarningMsg   = { fg = c.orange },

  -- Code
  Comment      = { fg = c.comment, italic = true },
  Keyword      = { fg = c.accent },
  Statement    = { fg = c.accent },
  Conditional  = { fg = c.accent },
  Repeat       = { fg = c.loop },
  Include      = { fg = c.loop },
  PreProc      = { fg = c.accent },
  StorageClass = { fg = c.accent },
  String       = { fg = c.green },
  Character    = { fg = c.green },
  Constant     = { fg = c.green },
  Number       = { fg = c.green },
  Boolean      = { fg = c.green },
  Function     = { fg = c.orange },
  Identifier   = { fg = c.fg },
  Type         = { fg = c.cyan },
  Special      = { fg = c.loop },
  Operator     = { fg = c.accent },
  Delimiter    = { fg = c.fg },
  Tag          = { fg = c.accent },
  Error        = { fg = c.red },
  Todo         = { fg = c.bg, bg = c.orange, bold = true },

  -- Tree-sitter
  ["@variable"]             = { fg = c.fg },
  ["@variable.builtin"]     = { fg = c.accent },
  ["@variable.parameter"]   = { fg = c.fg, italic = true },
  ["@variable.member"]      = { fg = c.accent },
  ["@property"]             = { fg = c.accent },
  ["@operator"]             = { fg = c.accent },
  ["@function.builtin"]     = { fg = c.orange },
  ["@constructor"]          = { fg = c.cyan },
  ["@type.builtin"]         = { fg = c.cyan },
  ["@keyword.import"]       = { fg = c.loop },
  ["@keyword.repeat"]       = { fg = c.loop },
  ["@keyword.coroutine"]    = { fg = c.loop, italic = true },
  ["@keyword.new"]          = { fg = c.loop },
  -- C#: types in blue, like keywords (JS/TS types stay cyan)
  ["@type.c_sharp"]            = { fg = c.accent },
  ["@type.builtin.c_sharp"]    = { fg = c.accent },
  ["@type.definition.c_sharp"] = { fg = c.accent },
  ["@punctuation.special"]  = { fg = c.cyan },
  ["@tag"]                  = { fg = c.accent },
  ["@tag.attribute"]        = { fg = c.accent },
  ["@tag.delimiter"]        = { fg = c.fg },
  ["@markup.heading"]       = { fg = c.accent, bold = true },
  ["@markup.raw"]           = { fg = c.green },
  ["@markup.link"]          = { fg = c.cyan, underline = true },
  ["@markup.italic"]        = { italic = true },
  ["@markup.strong"]        = { bold = true },

  -- Diagnostics and git diffs
  DiagnosticError = { fg = c.red },
  DiagnosticWarn  = { fg = c.orange },
  DiagnosticInfo  = { fg = c.cyan },
  DiagnosticHint  = { fg = c.green },
  DiffAdd         = { fg = c.green },
  DiffChange      = { fg = c.orange },
  DiffDelete      = { fg = c.red },
  Added           = { fg = c.green },
  Changed         = { fg = c.orange },
  Removed         = { fg = c.red },
}

vim.cmd("highlight clear")
vim.g.colors_name = "aura-spirit"
opt.termguicolors = true
opt.cursorline = true
for group, spec in pairs(highlights) do
  vim.api.nvim_set_hl(0, group, spec)
end
