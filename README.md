# dotfiles

My terminal setup for **zsh** on macOS and Linux: fuzzy finding, smart folder jumping, and fast search.

## Tools

| Tool                                             | What it does                                  |
| ------------------------------------------------ | --------------------------------------------- |
| [fzf](https://github.com/junegunn/fzf)           | Fuzzy finder for files, history and processes |
| [zoxide](https://github.com/ajeetdsouza/zoxide)  | `z` jumps to folders you've visited           |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Fast search inside files                      |
| [bat](https://github.com/sharkdp/bat)            | File previews with syntax highlighting        |

## Install

```sh
git clone https://github.com/YOUR-USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

The installer:

1. Installs the tools (Homebrew, apt, dnf, pacman or zypper)
2. Backs up any existing `~/.zshrc`
3. Links `~/.zshrc` to `~/dotfiles/zshrc`

Then open a new terminal, or run `exec zsh`.

## Shortcuts

| Keys / command           | Does                                                                                             |
| ------------------------ | ------------------------------------------------------------------------------------------------ |
| **Ctrl+R**               | Search command history                                                                           |
| **Ctrl+F** / **Ctrl+T**  | Pick a file, paste its name into the command                                                     |
| **Option+C** / **Alt+C** | Pick a subfolder and go into it                                                                  |
| `z name` / `zi`          | Jump to a folder you've visited / pick from a list                                               |
| `f`                      | Find a file and open it in its default app                                                       |
| `fd`                     | Find a file and go to its folder                                                                 |
| `fgrep text`             | Search inside files. **Enter** to view, **Ctrl+E** to edit in vim, **Ctrl+O** to open in VS Code |
| `fk`                     | Find a running program and force-quit it                                                         |

To build the habit, see [PRACTICE.md](PRACTICE.md).

## Machine-specific settings

Settings for one machine only (paths, API keys, prompt tweaks) go in `~/.zshrc.local`.
It loads automatically and is **not** part of this repo, so secrets never end up on GitHub.

## Files

| File          | Purpose                                 |
| ------------- | --------------------------------------- |
| `zshrc`       | The shell config (linked to `~/.zshrc`) |
| `install.sh`  | One-time setup script                   |
| `PRACTICE.md` | Short exercises and cheat sheet         |
