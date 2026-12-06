# dotfiles

My minimal terminal setup for **zsh** on macOS and Linux. Everyday commands (`ls`, `cd`, `mkdir`, `touch`, `open`) stay the same. On top of them, a few keys find files and folders fast.

## Install

```sh
git clone https://github.com/AbhisheshPradhan/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh
```

The installer installs the tools, backs up any existing `~/.zshrc`, and links `~/.zshrc` to `~/.dotfiles/zshrc`. It links your VS Code, Ghostty and Neovim config the same way. Then open a new terminal, or run `exec zsh`.

Keep `~/.dotfiles`: your config files point into it. Any change you make (in `~/.zshrc` or VS Code's settings screen) lands in the repo, so `git commit` and `git push` back it up.

## What you get

| Keys / command | Does                                |
| -------------- | ----------------------------------- |
| **Ctrl+F**     | Find a file                         |
| **Ctrl+G**     | Find a folder                       |
| **Ctrl+R**     | Re-run an old command               |
| `z name`       | Jump to a folder you've used before |
| `fgrep text`   | Search inside files                 |
| `fk`           | Force-quit a stuck program          |

On an **empty prompt**, Ctrl+F and Ctrl+G **open** what you pick. **Partway through a command** (`cp `, `mv `, `code `…), they **paste the path** instead.

Inside a list:

| Key        | Does                                                                               |
| ---------- | ---------------------------------------------------------------------------------- |
| **Enter**  | Open: read the file in the terminal (images/PDFs → Preview), or go into the folder |
| **Ctrl+E** | Edit in Neovim                                                                     |
| **Ctrl+G** | Go to the file's folder                                                            |
| **Esc**    | Cancel                                                                             |

To build the habit, see [PRACTICE.md](PRACTICE.md).

## Neovim

`vim` opens Neovim, and it's the default editor (`$EDITOR`).

Editing is standard Vim: `v`/`V` to select, `ciw` to change a word, `u` to undo. Arrow keys are disabled in Normal mode to build the `hjkl` habit.

Copying uses the system clipboard. Over SSH it lands on the machine you're typing on.

Syntax highlighting uses Tree-sitter with my VS Code theme (Aura Dracula Spirit Soft) on a black background, with blue in place of its purple. Plugins install themselves the first time you open Neovim (`:Lazy` shows them). The colours are at the bottom of `nvim/init.lua`.

Saving a JS, TS, JSON, CSS, HTML, Markdown or YAML file formats it with Prettier, the same as VS Code. **Space+F** formats without saving. Prettier's default settings live in `prettierrc` (linked to `~/.prettierrc`); a project's own `.prettierrc` wins over it.

## Tools

[fzf](https://github.com/junegunn/fzf) (fuzzy lists) · [zoxide](https://github.com/ajeetdsouza/zoxide) (`z`) · [ripgrep](https://github.com/BurntSushi/ripgrep) (fast search) · [bat](https://github.com/sharkdp/bat) (syntax-highlighted previews) · [Neovim](https://neovim.io) (editor; `vim` opens it)

## Machine-specific settings

Paths, API keys and prompt tweaks for one machine go in `~/.zshrc.local`. It loads automatically and is **not** part of this repo, so secrets never end up on GitHub.

## Files

| File                     | Purpose                                                                                                                            |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------- |
| `zshrc`                  | The shell config (linked to `~/.zshrc`)                                                                                            |
| `install.sh`             | One-time setup script                                                                                                              |
| `PRACTICE.md`            | Short exercises and cheat sheet                                                                                                    |
| `vscode/`                | VS Code `settings.json`, `keybindings.json` (linked into VS Code's settings folder) and `extensions.txt` (installed by the script) |
| `ghostty/config.ghostty` | Ghostty config (linked to `~/.config/ghostty/config.ghostty`)                                                                      |
| `nvim/init.lua`          | Neovim config (linked to `~/.config/nvim/init.lua`)                                                                                |
| `prettierrc`             | Default Prettier settings for VS Code and Neovim (linked to `~/.prettierrc`)                                                       |

Install VS Code and Ghostty yourself first; the script only links their config. To refresh the extension list: `code --list-extensions > ~/.dotfiles/vscode/extensions.txt`
