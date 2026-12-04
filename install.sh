#!/usr/bin/env bash
# =============================================================================
#  install.sh: bootstrap the zsh + fzf/zoxide/ripgrep/bat setup
#
#  Usage:
#    git clone https://github.com/<you>/dotfiles.git ~/dotfiles
#    cd ~/dotfiles && ./install.sh
#
#  What it does (you can safely run it more than once):
#    1. Installs zsh, fzf, zoxide, ripgrep, bat (apt / dnf / pacman / zypper / brew)
#    2. Fixes distro quirks (batcat -> bat, fzf too old for `fzf --zsh`)
#    3. Backs up any existing ~/.zshrc and symlinks ~/dotfiles/zshrc in its place
#    4. Offers to make zsh your login shell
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
      brew install zsh fzf zoxide ripgrep bat
      ;;
    Linux)
      if have apt-get; then
        info "Installing packages with apt"
        $SUDO apt-get update
        $SUDO apt-get install -y zsh fzf ripgrep bat git curl xdg-utils
        # zoxide is missing from some older Debian/Ubuntu releases.
        $SUDO apt-get install -y zoxide || warn "zoxide not in apt; will use its official installer"
      elif have dnf; then
        info "Installing packages with dnf"
        $SUDO dnf install -y zsh fzf ripgrep bat zoxide git curl xdg-utils
      elif have pacman; then
        info "Installing packages with pacman"
        $SUDO pacman -Syu --needed --noconfirm zsh fzf ripgrep bat zoxide git curl xdg-utils
      elif have zypper; then
        info "Installing packages with zypper"
        $SUDO zypper install -y zsh fzf ripgrep bat zoxide git curl xdg-utils
      else
        die "No supported package manager found (apt, dnf, pacman, zypper)."
      fi
      ;;
    *)
      die "Unsupported OS: $(uname -s)"
      ;;
  esac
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
main() {
  [[ -f "$DOTFILES_DIR/zshrc" ]] || die "zshrc not found in $DOTFILES_DIR"

  install_packages
  fix_quirks
  link_file "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
  set_default_shell

  echo
  info "Done. Start a new terminal, or run:  exec zsh"
}

main "$@"
