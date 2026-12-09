# dotfiles

My keyboard-first setup for **zsh**, **tmux**, **Neovim** and **Ghostty** on macOS and Linux, plus **Hyprland** on my Arch desktop. Everyday commands (`ls`, `cd`, `mkdir`, `touch`, `open`) stay the same. On top of them, a few keys find files and folders fast.

## Install

```sh
git clone https://github.com/AbhisheshPradhan/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh
```

The installer installs the tools, backs up any existing `~/.zshrc`, and links `~/.zshrc` to `~/.dotfiles/zshrc`. It links the other configs (Neovim, tmux, Ghostty, VS Code, and on Linux Hyprland, rofi and Waybar) the same way, and adds the git aliases in `gitconfig` to your `~/.gitconfig` (with `include.path`, so your name and email stay). On Arch it also installs the desktop: Hyprland, hyprlock, hypridle, Waybar, rofi, Ghostty, SDDM and the fonts. If no login screen is enabled yet, it asks before turning on SDDM. Then open a new terminal, or run `exec zsh`.

Keep `~/.dotfiles`: your config files point into it. Any change you make lands in the repo, so `git commit` and `git push` back it up. On another machine, `git pull` picks it up.

## Shell (zsh)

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

The everyday keys for the shell, tmux and Neovim are on one page: [CHEATSHEET.md](CHEATSHEET.md).

## tmux

The prefix is **Ctrl+Space** (press it, let go, then the next key). Everything else is tmux's default keys.

| Keys / command        | Does                                             |
| --------------------- | ------------------------------------------------ |
| `tmux`                | Start a session in the current folder            |
| `tmux a`              | Go back to your last session                     |
| prefix `%`            | Split left/right                                 |
| **Ctrl+h / Ctrl+l**   | Move between panes and Neovim splits (no prefix) |
| prefix `z`            | Zoom a pane, and back                            |
| prefix `d`            | Leave; everything keeps running                  |
| prefix `Ctrl+l`       | Clear the shell (Ctrl+l alone moves right)       |
| prefix `r`            | Reload `tmux.conf`                               |

Sessions live on the machine that runs them. Over SSH, run tmux on the remote machine: close the connection, reconnect, `tmux a`, and you're back where you left off.

## Neovim

`vim` opens Neovim, and it's the default editor (`$EDITOR`). The config is [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) with a few changes, on purpose, so most of what you learn is stock Neovim.

| Keys          | Does                       |
| ------------- | -------------------------- |
| `Space sf`    | Find a file                |
| `Space sg`    | Search the project         |
| `Space Space` | Switch between open files  |
| `grd`         | Go to definition           |
| `Ctrl+o`      | Jump back                  |
| `grr`         | List references            |
| `grn`         | Rename everywhere          |
| `gra`         | Code actions (quick fixes) |
| `K`           | Hover docs                 |
| `Space f`     | Format without saving      |

Press **Space** and wait to see every leader key.

**Language servers:** `clangd` for C and `tsc` (TypeScript 7) for JavaScript and TypeScript. Mason installs them, and the formatters, the first time you open Neovim.

**Format on save:** C (clang-format), C# (csharpier), and JS, TS, JSON, CSS, HTML, Markdown and YAML (Prettier, the same as VS Code). Prettier's default settings live in `prettierrc` (linked to `~/.prettierrc`); a project's own `.prettierrc` wins over it.

**Other changes from kickstart:** 2-space indent, a blinking cursor, arrow keys disabled in Normal mode to build the `hjkl` habit, and [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) for Ctrl+h/j/k/l. Extra plugins go in `nvim/lua/custom/plugins/`.

**Plugins** use Neovim's built-in plugin manager and install themselves the first time you open Neovim. `nvim/nvim-pack-lock.json` pins their versions so every machine gets the same ones.

**Colours** are in `nvim/lua/aura.lua`: my VS Code theme (Aura Dracula Spirit Soft) on a black background, with blue syntax and a teal interface.

Copying uses the system clipboard. Over SSH it lands on the machine you're typing on.

## Ghostty

Black background, JetBrains Mono, and a neon blinking cursor (`#00f5ff`) with two shaders in `ghostty/shaders/`:

- `cursor_warp.glsl`: a trail when the cursor jumps (from [sahaj-b/ghostty-cursor-shaders](https://github.com/sahaj-b/ghostty-cursor-shaders), MIT)
- `cursor_glow.glsl`: a soft glow around the cursor. `GLOW_STRENGTH` and `GLOW_SIZE` at the top tune it

Shaders run on the GPU, so they don't slow typing. Restart Ghostty after changing them.

## Moving around

The same four keys work at every level:

| Level                     | Move left/down/up/right |
| ------------------------- | ----------------------- |
| Windows (Hyprland)        | **Super** + h/j/k/l     |
| tmux panes, Neovim splits | **Ctrl** + h/j/k/l      |
| Text                      | h/j/k/l                 |

## Linux desktop (Arch + Hyprland)

Caps Lock is Escape. Alt and Super are swapped, so **Super is the key next to Space**.

| Keys                        | Does                                  |
| --------------------------- | ------------------------------------- |
| **Super+Space**             | App launcher (rofi)                   |
| **Super+Enter**             | Terminal (Ghostty)                    |
| **Super+Q**                 | Close window                          |
| **Super+h/j/k/l**           | Focus window                          |
| **Super+Shift+h/j/k/l**     | Swap window                           |
| **Super+T**                 | Flip split direction                  |
| **Super+V**                 | Float / unfloat window                |
| **Super+W**                 | Pick a wallpaper                      |
| **F1–F4**                   | Switch workspace                      |
| **Super+Shift+1–4**         | Move window to workspace              |
| **Super+1–9**               | Sends Alt+1–9 to the app (tab switch) |
| **Ctrl+Super+Q**            | Lock the screen (same keys as the Mac) |

**Lock screen** (hyprlock): the wallpaper, blurred, behind a white clock and date, with a teal password box. The box goes white while it checks, red on a wrong password and amber when Caps Lock is on. hypridle locks after 10 minutes idle and turns the screen off a minute later. Arch locks you out for 10 minutes after 3 wrong passwords; `sudo faillock --user $USER --reset` clears it (works over SSH).

**Login screen** (SDDM, `hypr-lock` theme): made to match the lock screen, with Restart and Shut down at the bottom right. It also unlocks your password vault (gnome-keyring). The first login picks the user who ran `install.sh`; after that, SDDM remembers the last user. Preview it without logging out: `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hypr-lock`.

**Wallpaper**: press **Super+W** to pick one (with previews). The desktop changes straight away, and the lock and login screens follow. To add one, drop an image (png, jpg or webp) into `~/Pictures/Wallpapers`; it's outside this repo so big images don't bloat git. The default in `wallpapers/` is always in the list too. From a terminal: `wallpaper <image>` or `wallpaper next`.

**Waybar** (top bar): white text on dark pills; the current workspace is teal. It reloads by itself when you save `waybar/style.css`; after changing `config.jsonc`, run `pkill -SIGUSR2 waybar`.

**PDFs and images** open in [zathura](https://pwmt.org/projects/zathura/) (vim keys) and [imv](https://sr.ht/~exec64/imv/); `install.sh` sets them as the defaults.

**Monitors** run at their highest refresh rate (`mode = "highrr"`), and the login screen matches it.


The colours match: teal (`#1ae5cc`) for the active window border, tmux, rofi, Waybar's current workspace and Neovim's interface.

## Tools

[fzf](https://github.com/junegunn/fzf) (fuzzy lists) · [zoxide](https://github.com/ajeetdsouza/zoxide) (`z`) · [ripgrep](https://github.com/BurntSushi/ripgrep) (fast search) · [bat](https://github.com/sharkdp/bat) (syntax-highlighted previews) · [tmux](https://github.com/tmux/tmux) (sessions and panes) · [Neovim](https://neovim.io) (editor; `vim` opens it)

## Machine-specific settings

Paths, API keys and prompt tweaks for one machine go in `~/.zshrc.local`. It loads automatically and is **not** part of this repo, so secrets never end up on GitHub.

On Linux, Hyprland settings for one machine go in `~/.config/hypr/machine.lua` (also not in the repo; `hypr/machine.example.lua` shows the format). Monitors run at their highest refresh rate automatically (`mode = "highrr"`); use this file only for a monitor that needs an exact mode.

## Files

| File / folder            | Purpose                                                                          |
| ------------------------ | -------------------------------------------------------------------------------- |
| `zshrc`                  | Shell config (linked to `~/.zshrc`)                                              |
| `install.sh`             | One-time setup script                                                            |
| `CHEATSHEET.md`          | The everyday keys on one page                                                    |
| `tmux.conf`              | tmux config (linked to `~/.config/tmux/tmux.conf`)                               |
| `nvim/`                  | Neovim config (linked to `~/.config/nvim`)                                       |
| `ghostty/`               | Ghostty config and cursor shaders (`config.ghostty` → `~/.config/ghostty/`)      |
| `hypr/hyprland.lua`      | Hyprland config, Linux only (linked to `~/.config/hypr/hyprland.lua`)            |
| `hypr/hyprlock.conf`     | Lock screen (linked to `~/.config/hypr/hyprlock.conf`)                           |
| `hypr/hypridle.conf`     | Idle lock and screen-off timers (linked to `~/.config/hypr/hypridle.conf`)       |
| `hypr/hyprpaper.conf`    | Desktop wallpaper (linked to `~/.config/hypr/hyprpaper.conf`)                    |
| `scripts/wallpaper.sh`   | Wallpaper picker, Super+W (linked to `~/.local/bin/wallpaper`)                   |
| `hypr/machine.example.lua` | Format for `~/.config/hypr/machine.lua` (per-machine Hyprland settings)        |
| `sddm/`                  | Login screen theme, refresh-rate script and SDDM settings (installed by the script) |
| `wallpapers/`            | Default wallpaper; your others go in `~/Pictures/Wallpapers` (Super+W)           |
| `rofi/config.rasi`       | App launcher, Linux only (linked to `~/.config/rofi/config.rasi`)                |
| `waybar/`                | Status bar, Linux only (linked to `~/.config/waybar`)                            |
| `vscode/`                | VS Code `settings.json` and `extensions.txt` (installed by the script)           |
| `prettierrc`             | Default Prettier settings for VS Code and Neovim (linked to `~/.prettierrc`)     |
| `gitconfig`              | git aliases, e.g. `git t` for a log graph (included from `~/.gitconfig`)         |

Install VS Code (and Ghostty, except on Arch) yourself first; the script only links their config. To refresh the extension list: `code --list-extensions > ~/.dotfiles/vscode/extensions.txt`
