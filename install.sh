#!/usr/bin/env bash
# =============================================================================
#  install.sh: bootstrap the zsh + fzf/zoxide/ripgrep/bat setup
#
#  Usage:
#    git clone https://github.com/AbhisheshPradhan/dotfiles.git ~/.dotfiles
#    cd ~/.dotfiles && ./install.sh
#
#  What it does (you can safely run it more than once):
#    1. Installs zsh, fzf, zoxide, ripgrep, bat, neovim tmux (apt / dnf / pacman / zypper / brew)
#       and the JetBrains Mono font; on Arch, also the Hyprland desktop (and asks
#       before enabling SDDM)
#    2. Fixes distro quirks (batcat -> bat, fzf too old for `fzf --zsh`)
#    3. Backs up any existing ~/.zshrc and symlinks ~/.dotfiles/zshrc in its place
#    4. Offers to make zsh your login shell
#    5. Links VS Code, Ghostty and neovim tmux config, and installs VS Code extensions
#       (install the apps yourself; missing apps/files are skipped)
#    6. Adds the repo's gitconfig (aliases) to ~/.gitconfig with include.path
#
#  Config files are symlinked, so keep this folder: edits you make to them
#  land in the repo, ready to commit and push.
# =============================================================================
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"
export PATH="$LOCAL_BIN:$HOME/.fzf/bin:$PATH"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! \033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx \033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Use sudo only when we are not already root.
SUDO=""
if [[ $EUID -ne 0 ]]; then
  have sudo && SUDO="sudo" || warn "sudo not found; system package installs may fail"
fi

# -----------------------------------------------------------------------------
# 1. Packages
# -----------------------------------------------------------------------------
install_packages() {
  case "$(uname -s)" in
    Darwin)
      have brew || die "Homebrew not found. Install it from https://brew.sh first."
      info "Installing packages with Homebrew"
      brew install zsh fzf zoxide ripgrep bat neovim tmux tree-sitter-cli prettier
      ;;
    Linux)
      if have apt-get; then
        info "Installing packages with apt"
        $SUDO apt-get update
        $SUDO apt-get install -y zsh fzf ripgrep bat neovim tmux git curl xdg-utils
        # zoxide is missing from some older Debian/Ubuntu releases.
        $SUDO apt-get install -y zoxide || warn "zoxide not in apt; will use its official installer"
      elif have dnf; then
        info "Installing packages with dnf"
        $SUDO dnf install -y zsh fzf ripgrep bat zoxide neovim tmux git curl xdg-utils
      elif have pacman; then
        info "Installing packages with pacman"
        $SUDO pacman -Syu --needed --noconfirm zsh fzf ripgrep bat zoxide neovim tmux tree-sitter-cli gcc prettier git curl xdg-utils
      elif have zypper; then
        info "Installing packages with zypper"
        $SUDO zypper install -y zsh fzf ripgrep bat zoxide neovim tmux git curl xdg-utils
      else
        die "No supported package manager found (apt, dnf, pacman, zypper)."
      fi
      ;;
    *)
      die "Unsupported OS: $(uname -s)"
      ;;
  esac
}

# Font used by VS Code. Installed separately so a missing package only warns.
install_fonts() {
  local ok=0
  case "$(uname -s)" in
    Darwin)       brew install --cask font-jetbrains-mono && ok=1 ;;
    *)
      if   have apt-get; then $SUDO apt-get install -y fonts-jetbrains-mono && ok=1
      elif have dnf;     then $SUDO dnf install -y jetbrains-mono-fonts-all && ok=1
      elif have pacman;  then $SUDO pacman -S --needed --noconfirm ttf-jetbrains-mono && ok=1
      elif have zypper;  then $SUDO zypper install -y jetbrains-mono-fonts && ok=1
      fi ;;
  esac || true
  (( ok )) || warn "Could not install JetBrains Mono; get it from https://www.jetbrains.com/lp/mono/"
}

# Programs the Hyprland, lock, idle, bar and login configs need. Arch (pacman) only.
install_desktop() {
  [[ "$(uname -s)" == Linux ]] && have pacman || return 0
  info "Installing the Hyprland desktop with pacman"
  $SUDO pacman -S --needed --noconfirm hyprland hyprlock hypridle hyprpaper hyprpolkitagent waybar rofi \
    ghostty playerctl xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm xorg-server \
    xorg-xrandr imagemagick ttf-jetbrains-mono-nerd zathura zathura-pdf-mupdf imv

  # Open PDFs in zathura and images in imv (Ctrl+F, `open`, file managers)
  if have xdg-mime; then
    xdg-mime default org.pwmt.zathura.desktop application/pdf
    xdg-mime default imv.desktop image/png image/jpeg image/gif image/webp image/bmp image/tiff
  fi

  # Turn on SDDM only if no other login screen (gdm, greetd...) is enabled, and only if asked
  if systemctl is-enabled display-manager.service >/dev/null 2>&1; then
    info "A display manager is already enabled; leaving it alone"
  else
    local reply
    read -rp "Enable SDDM as your login screen? [y/N] " reply
    if [[ "$reply" == [yY]* ]]; then
      $SUDO systemctl enable sddm.service
    fi
  fi
}

# -----------------------------------------------------------------------------
# 2. Distro quirks
# -----------------------------------------------------------------------------
fix_quirks() {
  mkdir -p "$LOCAL_BIN"

  # Debian/Ubuntu name the binary `batcat`; add a `bat` shim in ~/.local/bin.
  if ! have bat && have batcat; then
    info "Linking batcat -> $LOCAL_BIN/bat"
    ln -sf "$(command -v batcat)" "$LOCAL_BIN/bat"
  fi

  # zoxide fallback: the official installer puts it in ~/.local/bin.
  if ! have zoxide; then
    info "Installing zoxide via its official install script"
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
  fi

  # Older distro fzf builds (e.g. Ubuntu 22.04) lack `fzf --zsh`.
  # Install the latest release to ~/.fzf/bin, which the zshrc puts on PATH.
  if ! have fzf || ! fzf --zsh >/dev/null 2>&1; then
    info "Installing a current fzf to ~/.fzf (distro version is missing or too old)"
    if [[ -d "$HOME/.fzf/.git" ]]; then
      git -C "$HOME/.fzf" pull --ff-only
    else
      git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
    fi
    "$HOME/.fzf/install" --bin
  fi
}

# -----------------------------------------------------------------------------
# 3. Symlinks (with timestamped backups)
# -----------------------------------------------------------------------------
link_file() {
  local src="$1" dest="$2"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    info "$dest already links to $src"
    return
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup
    backup="$dest.backup.$(date +%Y%m%d-%H%M%S)"
    mv "$dest" "$backup"
    info "Backed up existing $dest -> $backup"
  fi

  ln -s "$src" "$dest"
  info "Linked $dest -> $src"
}

# -----------------------------------------------------------------------------
# 4. Default shell
# -----------------------------------------------------------------------------
set_default_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)" || { warn "zsh not found; skipping chsh"; return; }

  if [[ "$(basename "${SHELL:-}")" == "zsh" ]]; then
    info "zsh is already your login shell"
    return
  fi

  grep -qxF "$zsh_path" /etc/shells || echo "$zsh_path" | $SUDO tee -a /etc/shells >/dev/null

  info "Changing login shell to $zsh_path (you may be asked for your password)"
  chsh -s "$zsh_path" || warn "chsh failed; run it yourself: chsh -s $zsh_path"
}

# -----------------------------------------------------------------------------
# 5. App config (VS Code, Ghostty)
# -----------------------------------------------------------------------------
# Links a file from the repo, if it is there. Creates the target folder first.
link_config() {
  local src="$DOTFILES_DIR/$1" dest="$2"
  [[ -e "$src" ]] || return 0
  mkdir -p "$(dirname "$dest")"
  link_file "$src" "$dest"
}

link_app_configs() {
  # Linux desktop (Hyprland + rofi)
  if [[ "$(uname -s)" == Linux ]]; then
    link_config hypr/hyprland.lua "$HOME/.config/hypr/hyprland.lua"
    link_config hypr/hyprlock.conf "$HOME/.config/hypr/hyprlock.conf"
    link_config hypr/hypridle.conf "$HOME/.config/hypr/hypridle.conf"
    link_config hypr/hyprpaper.conf "$HOME/.config/hypr/hyprpaper.conf"
    link_config scripts/wallpaper.sh "$LOCAL_BIN/wallpaper"
    link_config rofi/config.rasi  "$HOME/.config/rofi/config.rasi"
    link_config waybar            "$HOME/.config/waybar"
  fi		

  # VS Code keeps its settings in a different folder on each OS
  # ("Darwin" is the name macOS reports for itself).
  local vscode_dir
  if [[ "$(uname -s)" == Darwin ]]; then
    vscode_dir="$HOME/Library/Application Support/Code/User"
  else
    vscode_dir="$HOME/.config/Code/User"
  fi

  link_config vscode/settings.json    "$vscode_dir/settings.json"
  link_config vscode/keybindings.json "$vscode_dir/keybindings.json"
  link_config ghostty/config.ghostty   "$HOME/.config/ghostty/config.ghostty"
  link_config nvim "$HOME/.config/nvim"
  link_config tmux.conf "$HOME/.config/tmux/tmux.conf"
  link_config prettierrc              "$HOME/.prettierrc"

  local ext_list="$DOTFILES_DIR/vscode/extensions.txt"
  if [[ -f "$ext_list" ]]; then
    if have code; then
      info "Installing VS Code extensions"
      grep -v '^[[:space:]]*\(#\|$\)' "$ext_list" | while read -r ext; do
        code --install-extension "$ext" >/dev/null || warn "Could not install extension: $ext"
      done
    else
      warn "VS Code not installed yet; install it, then re-run ./install.sh for extensions"
    fi
  fi
}

# git aliases: included from ~/.gitconfig (not linked over it, so your name and
# email stay)
include_gitconfig() {
  have git || return 0
  local inc="$DOTFILES_DIR/gitconfig"
  if git config --global --get-all include.path 2>/dev/null | grep -qxF "$inc"; then
    info "~/.gitconfig already includes $inc"
  else
    git config --global --add include.path "$inc"
    info "Added $inc to ~/.gitconfig"
  fi
}

# -----------------------------------------------------------------------------
# 6. Login screen (SDDM + hypr-lock theme), Linux only, if SDDM is installed
# -----------------------------------------------------------------------------
setup_login_screen() {
  [[ "$(uname -s)" == Linux ]] && have sddm || return 0
  info "Installing the hypr-lock SDDM theme"
  $SUDO rm -rf /usr/share/sddm/themes/hypr-lock
  $SUDO cp -r "$DOTFILES_DIR/sddm/hypr-lock" /usr/share/sddm/themes/
  # First login (before SDDM remembers anyone) defaults to whoever ran this script
  $SUDO sed -i "s/^defaultUser=.*/defaultUser=$USER/" /usr/share/sddm/themes/hypr-lock/theme.conf
  $SUDO install -Dm755 "$DOTFILES_DIR/sddm/Xsetup" /usr/local/share/sddm/Xsetup
  $SUDO install -Dm644 "$DOTFILES_DIR/sddm/sddm.conf.d/hypr-lock.conf" /etc/sddm.conf.d/hypr-lock.conf
  have xrandr || warn "xrandr missing: install xorg-xrandr for the login screen refresh rate"
  # Login screen wallpaper: SDDM can't read your home folder, so scripts/wallpaper.sh
  # keeps a blurred copy in this folder, which belongs to you (no sudo when you change it)
  $SUDO install -d -o "$USER" -g "$(id -gn)" -m 755 /usr/share/backgrounds/dotfiles
  mkdir -p "$HOME/Pictures/Wallpapers"   # your wallpaper collection (Super+W), kept out of git
  # Per-machine Hyprland settings file (not in git), from the example
  mkdir -p "$HOME/.config/hypr"
  [[ -e "$HOME/.config/hypr/machine.lua" ]] || cp "$DOTFILES_DIR/hypr/machine.example.lua" "$HOME/.config/hypr/machine.lua"
}

# -----------------------------------------------------------------------------
main() {
  [[ -f "$DOTFILES_DIR/zshrc" ]] || die "zshrc not found in $DOTFILES_DIR"

  install_packages
  install_fonts
  install_desktop
  fix_quirks
  link_file "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
  set_default_shell
  link_app_configs
  include_gitconfig
  setup_login_screen
  # Pick a wallpaper if none is set yet, and make the login screen's copy
  if [[ "$(uname -s)" == Linux ]] && have hyprpaper; then
    "$DOTFILES_DIR/scripts/wallpaper.sh" init || warn "Could not set a wallpaper: add images to wallpapers/"
  fi

  echo
  info "Done. Start a new terminal, or run:  exec zsh"
  info "Keep $DOTFILES_DIR: your config files link to it."
}

main "$@"
