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
--   Ctrl+Shift+Left/Right                   select by word
--   Option+Shift+Left/Right (Mac)           select by word
--   A plain arrow key                       ends the selection
--
--   With text selected:  y copy · d delete · c replace · p paste over it
-- -----------------------------------------------------------------------------
opt.keymodel = { "startsel", "stopsel" } -- shifted keys start, plain keys stop
opt.selection = "exclusive"              -- cursor sits between characters, like editors

local word_keys = {
  ["<C-S-Left>"] = "b", ["<C-S-Right>"] = "w",
  ["<M-S-Left>"] = "b", ["<M-S-Right>"] = "w",
}
for key, motion in pairs(word_keys) do
  map("n", key, "v" .. motion, { desc = "Select by word" })
  map("x", key, motion, { desc = "Extend selection by word" })
  map("i", key, "<C-o>v" .. motion, { desc = "Select by word" })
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
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
opt.rtp:prepend(lazypath)

-- Languages to highlight. Add more names here (see :TSInstall <Tab>).
local languages = {
  "bash", "c", "css", "go", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "rust", "toml", "tsx", "typescript", "vim",
  "vimdoc", "yaml",
}

require("lazy").setup({
  -- Colour scheme. Swap "tokyonight-night" for -storm, -moon or -day to taste.
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight-night")
    end,
  },

  -- Tree-sitter: highlighting that understands the code, not just keywords.
  -- Needs the tree-sitter CLI and a C compiler (install.sh adds them).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install(languages)
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf) -- skips languages with no parser
        end,
      })
    end,
  },
}, { install = { colorscheme = { "tokyonight-night" } } })
