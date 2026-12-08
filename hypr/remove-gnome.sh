#!/usr/bin/env bash
# =============================================================================
#  remove-gnome.sh: take GNOME off an Arch + Hyprland desktop
#
#  Run it on the desktop (over SSH is fine):  ~/.dotfiles/hypr/remove-gnome.sh
#
#  1. Installs what Hyprland needs that GNOME was quietly providing:
#     hyprlock + hypridle (lock screen), hyprpolkitagent (password prompts),
#     the Hyprland + GTK portals (screen sharing, file pickers), playerctl
#  2. Replaces GDM (GNOME's login screen) with greetd + tuigreet, so you still
#     get a login screen after GDM is gone. It is switched over, not restarted:
#     your current session keeps running until you reboot.
#  3. Removes GNOME's packages and anything only they needed. KEEP below stays.
#     pacman shows the full list and asks before removing anything.
#
#  Nothing here touches your home folder or your other apps.
# =============================================================================
set -euo pipefail

# GNOME bits worth keeping on Hyprland. Edit to taste.
KEEP=(
  nautilus        # file manager (Super+E)
  gnome-keyring   # stores passwords for VS Code, browsers, git
)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! \033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx \033[0m %s\n' "$*" >&2; exit 1; }

command -v pacman >/dev/null || die "This script is for Arch (pacman)."
[[ $EUID -ne 0 ]] || die "Run as your normal user; it uses sudo where needed."

# --- 1. Hyprland replacements ------------------------------------------------
info "Installing lock screen, polkit agent, portals and greeter"
sudo pacman -S --needed hyprlock hypridle hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk playerctl \
  greetd greetd-tuigreet ttf-jetbrains-mono "${KEEP[@]}"

# --- 2. Login screen: GDM -> greetd + tuigreet -------------------------------
if command -v start-hyprland >/dev/null; then
  HYPR_CMD=start-hyprland   # current Hyprland's recommended launcher
else
  HYPR_CMD=Hyprland
fi

info "Writing /etc/greetd/config.toml (tuigreet, starts $HYPR_CMD)"
[[ -f /etc/greetd/config.toml ]] && sudo cp /etc/greetd/config.toml "/etc/greetd/config.toml.backup.$(date +%Y%m%d-%H%M%S)"
sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --asterisks --greeting 'Welcome back' --theme 'border=cyan;title=cyan;greet=gray;prompt=cyan;time=cyan;input=white;action=darkgray;button=cyan' --cmd $HYPR_CMD"
user = "greeter"
EOF

current_dm="$(basename "$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null)" .service)"
case "$current_dm" in
  gdm)
    info "Switching login manager: GDM off, greetd on (takes effect on reboot)"
    sudo systemctl disable gdm
    sudo systemctl enable greetd ;;
  greetd)
    info "greetd is already your login manager" ;;
  ""|display-manager)
    info "No login manager enabled; enabling greetd"
    sudo systemctl enable greetd ;;
  *)
    warn "Your login manager is $current_dm, not GDM; leaving it alone." ;;
esac

# --- 3. Remove GNOME ----------------------------------------------------------
# Mark everything from the GNOME groups (plus GDM/shell bits) as "installed as a
# dependency", keep KEEP as explicit, then remove whatever nothing needs any more.
# That way pacman never removes something another app still depends on.
mapfile -t gnome_pkgs < <(
  { pacman -Qgq gnome gnome-extra 2>/dev/null
    pacman -Qq gdm gnome-shell gnome-session mutter gnome-control-center \
      gnome-settings-daemon xdg-desktop-portal-gnome gnome-shell-extensions 2>/dev/null
  } | sort -u
)

to_mark=()
for p in "${gnome_pkgs[@]}"; do
  [[ " ${KEEP[*]} " == *" $p "* ]] || to_mark+=("$p")
done

if (( ${#to_mark[@]} == 0 )); then
  info "No GNOME packages found. Nothing to remove."
else
  info "Marking ${#to_mark[@]} GNOME packages for removal"
  sudo pacman -D --asdeps "${to_mark[@]}" >/dev/null
  sudo pacman -D --asexplicit "${KEEP[@]}" >/dev/null

  mapfile -t orphans < <(pacman -Qdtq || true)
  if (( ${#orphans[@]} )); then
    echo
    warn "pacman will now list everything it is about to remove (GNOME, and any"
    warn "other leftovers nothing uses). Read it, then answer Y or n."
    echo
    sudo pacman -Rns "${orphans[@]}"
  fi
fi

# GNOME's own session file can linger if a package left it behind
sudo rm -f /usr/share/wayland-sessions/gnome*.desktop /usr/share/xsessions/gnome*.desktop

echo
info "Done. Reboot when convenient:  sudo reboot"
info "You'll get the tuigreet login (teal, keyboard only), then Hyprland."
info "If the greeter ever fails, SSH in still works, and Ctrl+Alt+F2 gives a text login."
info "Old GNOME settings in ~/.config, ~/.local/share/gnome-* are left alone; delete them if you like."
