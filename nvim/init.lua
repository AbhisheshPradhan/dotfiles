-- =============================================================================
--  ~/.config/nvim/init.lua: Neovim config (macOS + Linux)
--  Source of truth: ~/.dotfiles/nvim/init.lua (symlinked by install.sh)
-- =============================================================================

local opt = vim.opt
local map = vim.keymap.set

-- -----------------------------------------------------------------------------
-- Basics
-- -----------------------------------------------------------------------------
opt.number = true          -- line numbers
opt.mouse = "a"            -- mouse works in every mode
opt.ignorecase = true      -- search ignores case...
opt.smartcase = true       -- ...unless you type a capital
opt.expandtab = true       -- spaces, not tabs
opt.shiftwidth = 2
opt.tabstop = 2
opt.undofile = true        -- undo history survives closing the file

-- -----------------------------------------------------------------------------
-- Editor-style selection
--
--   Shift+arrows / Shift+Home / Shift+End   select by character / to line edge
--   Ctrl+Shift+Left/Right                   select word by word (see below)
--   Option+Shift+Left/Right (Mac)           same, on a Mac
--   A plain arrow key                       ends the selection
--
--   With text selected:  y copy · d delete · c replace · p paste over it
-- -----------------------------------------------------------------------------
opt.keymodel = { "startsel", "stopsel" } -- shifted keys start, plain keys stop
opt.selection = "exclusive"              -- cursor sits between characters, like editors

-- Word jumps that stop at BOTH ends of every word, like this:
--   |hello world  ->  hello| world  ->  hello |world  ->  hello world|
-- Ctrl+Left/Right (Option on Mac) just move; add Shift to select as you go.
opt.virtualedit = "onemore" -- lets the cursor sit just after the last word on a line

local word_edge = [[\k\@<=\k\@!\|\k\@<!\k]] -- end of a word, or start of one
function _G.WordEdge(backward)
  vim.fn.search(word_edge, backward and "bW" or "W")
end

for _, mod in ipairs({ "C", "M" }) do
  for dir, back in pairs({ Left = "true", Right = "false" }) do
    local jump = "<Cmd>lua WordEdge(" .. back .. ")<CR>"
    local move, sel = "<" .. mod .. "-" .. dir .. ">", "<" .. mod .. "-S-" .. dir .. ">"
    map({ "n", "i" }, move, jump, { desc = "Jump to next word edge" })
    map("x", move, "<Esc>" .. jump, { desc = "Stop selecting, jump to word edge" })
    map("n", sel, "v" .. jump, { desc = "Select to next word edge" })
    map("x", sel, jump, { desc = "Extend selection to next word edge" })
    map("i", sel, "<C-o>v" .. jump, { desc = "Select to next word edge" })
  end
end

-- -----------------------------------------------------------------------------
-- Clipboard: y / p use the system clipboard
--
--   Locally this uses pbcopy (Mac) or wl-clipboard (Linux).
--   Over SSH it copies to the clipboard of the machine you're typing on
--   (OSC 52, which Ghostty supports). To paste from it there, use the
--   terminal's own paste (Cmd+V / Ctrl+Shift+V) in insert mode.
-- -----------------------------------------------------------------------------
opt.clipboard = "unnamedplus"

if vim.env.SSH_TTY then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste_local()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste_local, ["*"] = paste_local },
  }
end

-- -----------------------------------------------------------------------------
-- Plugins (lazy.nvim): installs itself and the plugins below on first start
-- -----------------------------------------------------------------------------
vim.g.mapleader = " " -- Space starts custom shortcuts, e.g. Space+f to format

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
opt.rtp:prepend(lazypath)

-- Languages to highlight. Add more names here (see :TSInstall <Tab>).
local languages = {
  "bash", "c", "c_sharp", "css", "go", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "rust", "toml", "tsx", "typescript", "vim",
  "vimdoc", "yaml",
}

require("lazy").setup({
  -- Tree-sitter: highlighting that understands the code, not just keywords.
  -- Needs the tree-sitter CLI and a C compiler (install.sh adds them).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install(languages)
      -- In JS/TS, Tree-sitter labels `of` (for...of) as a loop keyword like
      -- `for`. Relabel it as an operator so it's blue while loops are red.
      -- `new` shares a label with typeof/in/is; give it its own so it can be red.
      local extra_queries = {
        javascript = '("of" @operator (#set! priority 105)) ("new" @keyword.new (#set! priority 105))',
        typescript = '("of" @operator (#set! priority 105)) ("new" @keyword.new (#set! priority 105))',
        tsx        = '("of" @operator (#set! priority 105)) ("new" @keyword.new (#set! priority 105))',
        c_sharp    = '("new" @keyword.new (#set! priority 105))',
      }
      local extended = {}
      local function extend_highlights(lang)
        if not lang or not extra_queries[lang] or extended[lang] then return end
        local files = vim.treesitter.query.get_files(lang, "highlights")
        if #files == 0 then return end -- parser not installed yet
        local parts = {}
        for _, file in ipairs(files) do
          parts[#parts + 1] = table.concat(vim.fn.readfile(file), "\n")
        end
        parts[#parts + 1] = extra_queries[lang]
        extended[lang] = pcall(vim.treesitter.query.set, lang, "highlights",
          table.concat(parts, "\n"))
      end

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          extend_highlights(vim.treesitter.language.get_lang(args.match))
          pcall(vim.treesitter.start, args.buf) -- skips languages with no parser
        end,
      })
    end,
  },

  -- Animated cursor: it glides to where it's going instead of jumping.
  {
    "sphamba/smear-cursor.nvim",
    opts = {
      cursor_color = "#1ae5cc", -- keep in step with c.cursor below
      -- show only the animated cursor, not the terminal cursor as well
      hide_target_hack = true,
      never_draw_over_target = true,
      -- faster, snappier movement
      stiffness = 0.8,
      trailing_stiffness = 0.6,
      stiffness_insert_mode = 0.7,
      trailing_stiffness_insert_mode = 0.7,
      damping = 0.95,
      damping_insert_mode = 0.95,
      distance_stop_animating = 0.5,
    },
  },

  -- Format on save with Prettier, like VS Code. Prettier comes from the
  -- project's node_modules if it has one, otherwise from the global install.
  -- Settings come from the project's .prettierrc, or ~/.prettierrc (dotfiles).
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>f", function() require("conform").format() end, desc = "Format file" },
    },
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" }, javascriptreact = { "prettier" },
        typescript = { "prettier" }, typescriptreact = { "prettier" },
        json = { "prettier" }, jsonc = { "prettier" },
        css = { "prettier" }, scss = { "prettier" }, html = { "prettier" },
        markdown = { "prettier" }, yaml = { "prettier" },
      },
      format_on_save = { timeout_ms = 2000, lsp_format = "fallback" },
    },
  },
})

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

-- Blinking cursor in the theme's teal: block in normal mode, bar when typing.
-- (Ghostty's cursor-color in ghostty/config.ghostty is the same teal.)
opt.guicursor = table.concat({
  "n-v-c-sm:block-Cursor",
  "i-ci-ve:ver25-Cursor",
  "r-cr-o:hor20-Cursor",
  "a:blinkwait300-blinkon500-blinkoff500",
}, ",")

-- Up/Down never leave you in the indentation: if you'd land in the leading
-- spaces, jump to where the code starts (your column is still remembered).
function _G.SnapToCode()
  local first = vim.fn.getline("."):find("%S") or 0
  if first > 0 and vim.fn.col(".") < first then
    local want = vim.fn.winsaveview().curswant
    vim.fn.cursor(vim.fn.line("."), first)
    vim.fn.winrestview({ curswant = want })
  end
end
for _, key in ipairs({ "<Up>", "<Down>" }) do
  vim.keymap.set({ "n", "x", "i" }, key, key .. "<Cmd>lua SnapToCode()<CR>",
    { desc = "Move, skipping indentation" })
end
for _, key in ipairs({ "j", "k" }) do
  vim.keymap.set({ "n", "x" }, key, key .. "<Cmd>lua SnapToCode()<CR>",
    { desc = "Move, skipping indentation" })
end
