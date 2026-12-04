# dotfiles

My minimal terminal setup for **zsh** on macOS and Linux. Everyday commands (`ls`, `cd`, `mkdir`, `touch`, `open`) stay the same. On top of them, a few keys find files and folders fast.

## Install

```sh
git clone https://github.com/YOUR-USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

The installer installs the tools, backs up any existing `~/.zshrc`, and links `~/.zshrc` to `~/dotfiles/zshrc`. Then open a new terminal, or run `exec zsh`.

## What you get

| Keys / command | Does |
|---|---|
| **Ctrl+F** | Find a file |
| **Ctrl+G** | Find a folder |
| **Ctrl+R** | Re-run an old command |
| `z name` | Jump to a folder you've used before |
| `fgrep text` | Search inside files |
| `fk` | Force-quit a stuck program |

On an **empty prompt**, Ctrl+F and Ctrl+G **open** what you pick. **Partway through a command** (`cp `, `mv `, `code `…), they **paste the path** instead.

Inside a list:

| Key | Does |
|---|---|
| **Enter** | Open: read the file in the terminal (images/PDFs → Preview), or go into the folder |
| **Ctrl+E** | Edit in vim |
| **Ctrl+O** | Open in VS Code |
| **Ctrl+G** | Go to the file's folder |
| **Esc** | Cancel |

To build the habit, see [PRACTICE.md](PRACTICE.md).

## Tools

[fzf](https://github.com/junegunn/fzf) (fuzzy lists) · [zoxide](https://github.com/ajeetdsouza/zoxide) (`z`) · [ripgrep](https://github.com/BurntSushi/ripgrep) (fast search) · [bat](https://github.com/sharkdp/bat) (syntax-highlighted previews)

## Machine-specific settings

Paths, API keys and prompt tweaks for one machine go in `~/.zshrc.local`. It loads automatically and is **not** part of this repo, so secrets never end up on GitHub.

## Files

| File | Purpose |
|---|---|
| `zshrc` | The shell config (linked to `~/.zshrc`) |
| `install.sh` | One-time setup script |
| `PRACTICE.md` | Short exercises and cheat sheet |
