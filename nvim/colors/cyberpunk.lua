-- -----------------------------------------------------------------------------
-- Colour scheme: cyberpunk
-- Built from abhisheshpradhan.com (near-black, yellow, red, dim greys) with the
-- teal of the Hyprland desktop as the interface colour.
--
-- Where your eyes go, in order:
--   red     loops and exits: for, while, break, continue, try, catch, throw
--   yellow  anything that runs: function and method names
--   teal    data: numbers, true/false, null, and types
--   purple  logic: keywords, operators (< && === ++), and properties (.length)
--   white   everything else: variables
--
-- To try other colours, change the values in `c` and run :colorscheme cyberpunk
-- -----------------------------------------------------------------------------
local c = {
  -- Backgrounds and greys (from the website)
  bg        = "#07080a",
  bg_float  = "#0d0f13", -- popups and floating windows
  bg_line   = "#0f1116", -- the line the cursor is on
  border    = "#22262e", -- borders and separators
  line_nr   = "#3a3f48",
  comment   = "#7b828e", -- comments, brackets and punctuation
  fg        = "#c9ced6", -- variables and normal text
  bright    = "#eef1f5", -- CONSTANTS, in bold

  -- Code colours
  yellow    = "#fcee0a", -- functions and methods (website accent)
  red       = "#ff003c", -- loops, exceptions and errors (website red)
  purple    = "#a98bff", -- keywords, operators and properties
  teal      = "#1ae5cc", -- data and types; also the interface colour (Hyprland border)
  pink      = "#ffbde8", -- strings
  green     = "#05ffa1", -- regex, escapes and git additions
  orange    = "#ff9e3d", -- warnings
  visual    = "#0d2e2a", -- selected text (dark teal)
}

local highlights = {
  -- Editor
  Normal         = { fg = c.fg, bg = c.bg },
  NormalNC       = { fg = c.fg, bg = c.bg },
  NormalFloat    = { fg = c.fg, bg = c.bg_float },
  FloatBorder    = { fg = c.border, bg = c.bg_float },
  FloatTitle     = { fg = c.teal, bg = c.bg_float, bold = true },
  Cursor         = { fg = c.bg, bg = c.teal },
  CursorLine     = { bg = c.bg_line },
  CursorColumn   = { bg = c.bg_line },
  ColorColumn    = { bg = c.bg_line },
  CursorLineNr   = { fg = c.teal, bold = true },
  LineNr         = { fg = c.line_nr },
  SignColumn     = { bg = c.bg },
  WinSeparator   = { fg = c.border },
  VertSplit      = { fg = c.border },
  EndOfBuffer    = { fg = c.bg },
  NonText        = { fg = c.line_nr },
  Whitespace     = { fg = c.border },
  Visual         = { bg = c.visual },
  Search         = { fg = c.bg, bg = c.purple },
  IncSearch      = { fg = c.bg, bg = c.teal },
  CurSearch      = { fg = c.bg, bg = c.teal },
  Substitute     = { fg = c.bg, bg = c.red },
  MatchParen     = { fg = c.teal, bold = true, underline = true },
  Folded         = { fg = c.comment, bg = c.bg_float },
  Directory      = { fg = c.teal },
  Title          = { fg = c.teal, bold = true },
  ErrorMsg       = { fg = c.red, bold = true },
  WarningMsg     = { fg = c.orange },
  MoreMsg        = { fg = c.teal },
  Question       = { fg = c.teal },
  ModeMsg        = { fg = c.teal, bold = true },
  StatusLine     = { fg = c.fg, bg = c.bg_float },
  StatusLineNC   = { fg = c.comment, bg = c.bg },
  TabLine        = { fg = c.comment, bg = c.bg_float },
  TabLineFill    = { bg = c.bg },
  TabLineSel     = { fg = c.bg, bg = c.teal, bold = true },
  WinBar         = { fg = c.fg, bg = c.bg },
  WinBarNC       = { fg = c.comment, bg = c.bg },

  -- Completion and other popup menus
  Pmenu          = { fg = c.fg, bg = c.bg_float },
  PmenuSel       = { fg = c.bg, bg = c.teal, bold = true },
  PmenuSbar      = { bg = c.bg_float },
  PmenuThumb     = { bg = c.border },
  PmenuMatch     = { fg = c.teal, bold = true },
  PmenuMatchSel  = { fg = c.bg, bg = c.teal, bold = true },

  -- Syntax (used when Treesitter isn't running)
  Comment        = { fg = c.comment, italic = true },
  Keyword        = { fg = c.purple },
  Statement      = { fg = c.purple },
  Conditional    = { fg = c.purple },
  Repeat         = { fg = c.red },
  Exception      = { fg = c.red },
  Include        = { fg = c.purple },
  PreProc        = { fg = c.purple },
  StorageClass   = { fg = c.purple },
  Function       = { fg = c.yellow },
  Identifier     = { fg = c.fg },
  String         = { fg = c.pink },
  Character      = { fg = c.pink },
  Number         = { fg = c.teal },
  Float          = { fg = c.teal },
  Boolean        = { fg = c.teal },
  Constant       = { fg = c.bright, bold = true },
  Type           = { fg = c.teal },
  Structure      = { fg = c.teal },
  Special        = { fg = c.green },
  SpecialChar    = { fg = c.green },
  Operator       = { fg = c.purple },
  Delimiter      = { fg = c.comment },
  Tag            = { fg = c.teal },
  Todo           = { fg = c.bg, bg = c.yellow, bold = true },
  Error          = { fg = c.red },
  Underlined     = { underline = true },

  -- Treesitter
  ["@comment"]                 = { link = "Comment" },
  ["@keyword"]                 = { fg = c.purple },
  ["@keyword.function"]        = { fg = c.purple },
  ["@keyword.return"]          = { fg = c.purple },
  ["@keyword.conditional"]     = { fg = c.purple },
  ["@keyword.import"]          = { fg = c.purple },
  ["@keyword.operator"]        = { fg = c.purple }, -- new, typeof, of, in
  ["@keyword.coroutine"]       = { fg = c.purple }, -- async, await
  ["@keyword.repeat"]          = { fg = c.red },    -- for, while, do, break, continue
  ["@keyword.exception"]       = { fg = c.red },    -- try, catch, throw
  ["@function"]                = { fg = c.yellow },
  ["@function.call"]           = { fg = c.yellow },
  ["@function.method"]         = { fg = c.yellow },
  ["@function.method.call"]    = { fg = c.yellow },
  ["@function.builtin"]        = { fg = c.yellow },
  ["@constructor"]             = { fg = c.teal },
  ["@type"]                    = { fg = c.teal },
  ["@type.builtin"]            = { fg = c.teal, italic = true },
  ["@string"]                  = { fg = c.pink },
  ["@string.escape"]           = { fg = c.green },
  ["@string.regexp"]           = { fg = c.green },
  ["@number"]                  = { fg = c.teal },
  ["@number.float"]            = { fg = c.teal },
  ["@boolean"]                 = { fg = c.teal },
  ["@constant"]                = { fg = c.bright, bold = true },
  ["@constant.builtin"]        = { fg = c.teal }, -- null, undefined
  ["@variable"]                = { fg = c.fg },
  ["@variable.builtin"]        = { fg = c.fg },   -- console, this: plain, so .log stands out
  ["@variable.parameter"]      = { fg = c.fg, italic = true },
  ["@variable.member"]         = { fg = c.purple }, -- .length, .id
  ["@property"]                = { fg = c.purple },
  ["@module"]                  = { fg = c.fg },
  ["@operator"]                = { fg = c.purple }, -- < && === ++ --
  ["@punctuation.delimiter"]   = { fg = c.comment },
  ["@punctuation.bracket"]     = { fg = c.comment },
  ["@punctuation.special"]     = { fg = c.purple }, -- ${ } in template strings
  ["@tag"]                     = { fg = c.teal },
  ["@tag.builtin"]             = { fg = c.teal },
  ["@tag.attribute"]           = { fg = c.purple, italic = true },
  ["@tag.delimiter"]           = { fg = c.comment },
  ["@markup.heading"]          = { fg = c.teal, bold = true },
  ["@markup.raw"]              = { fg = c.pink },
  ["@markup.link"]             = { fg = c.teal, underline = true },
  ["@markup.link.url"]         = { fg = c.teal, underline = true },
  ["@markup.list"]             = { fg = c.purple },
  ["@markup.italic"]           = { italic = true },
  ["@markup.strong"]           = { bold = true },

  -- LSP
  LspReferenceText             = { bg = c.bg_float },
  LspReferenceRead             = { bg = c.bg_float },
  LspReferenceWrite            = { bg = c.bg_float, underline = true },
  LspInlayHint                 = { fg = c.line_nr, italic = true },
  LspSignatureActiveParameter  = { fg = c.teal, bold = true },

  -- Diagnostics
  DiagnosticError              = { fg = c.red },
  DiagnosticWarn               = { fg = c.orange },
  DiagnosticInfo               = { fg = c.teal },
  DiagnosticHint               = { fg = c.green },
  DiagnosticOk                 = { fg = c.green },
  DiagnosticUnderlineError     = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn      = { undercurl = true, sp = c.orange },
  DiagnosticUnderlineInfo      = { undercurl = true, sp = c.teal },
  DiagnosticUnderlineHint      = { undercurl = true, sp = c.green },
  DiagnosticUnnecessary        = { fg = c.comment },

  -- Git
  DiffAdd                      = { bg = "#06261a" },
  DiffChange                   = { bg = "#081f1c" },
  DiffDelete                   = { fg = c.red, bg = "#2a0510" },
  DiffText                     = { bg = "#0d3a34" },
  Added                        = { fg = c.green },
  Changed                      = { fg = c.teal },
  Removed                      = { fg = c.red },
  GitSignsAdd                  = { fg = c.green },
  GitSignsChange               = { fg = c.teal },
  GitSignsDelete               = { fg = c.red },

  -- Telescope
  TelescopeBorder              = { fg = c.border, bg = c.bg_float },
  TelescopeNormal              = { fg = c.fg, bg = c.bg_float },
  TelescopeTitle               = { fg = c.bg, bg = c.teal, bold = true },
  TelescopePromptPrefix        = { fg = c.teal },
  TelescopeSelection           = { fg = c.teal, bg = c.bg_line, bold = true },
  TelescopeSelectionCaret      = { fg = c.teal, bg = c.bg_line },
  TelescopeMatching            = { fg = c.yellow, bold = true },

  -- Plugins
  BlinkCmpLabelMatch           = { fg = c.yellow, bold = true },
  BlinkCmpKind                 = { fg = c.purple },
  WhichKey                     = { fg = c.teal },
  WhichKeyGroup                = { fg = c.purple },
  WhichKeyDesc                 = { fg = c.fg },
  NeoTreeDirectoryName         = { fg = c.fg },
  NeoTreeDirectoryIcon         = { fg = c.teal },
  NeoTreeRootName              = { fg = c.teal, bold = true },
  NeoTreeGitModified           = { fg = c.teal },
  NeoTreeGitAdded              = { fg = c.green },
  NeoTreeGitUntracked          = { fg = c.purple },
  MiniStatuslineModeNormal     = { fg = c.bg, bg = c.teal, bold = true },
  MiniStatuslineModeInsert     = { fg = c.bg, bg = c.yellow, bold = true },
  MiniStatuslineModeVisual     = { fg = c.bg, bg = c.purple, bold = true },
  MiniStatuslineModeReplace    = { fg = c.bg, bg = c.red, bold = true },
  MiniStatuslineModeCommand    = { fg = c.bg, bg = c.green, bold = true },
  MiniStatuslineDevinfo        = { fg = c.fg, bg = c.border },
  MiniStatuslineFilename       = { fg = c.comment, bg = c.bg_float },
  MiniStatuslineFileinfo       = { fg = c.fg, bg = c.border },
}

vim.cmd("highlight clear")
vim.g.colors_name = "cyberpunk"
vim.opt.termguicolors = true
vim.opt.cursorline = true
for group, spec in pairs(highlights) do
  vim.api.nvim_set_hl(0, group, spec)
end
