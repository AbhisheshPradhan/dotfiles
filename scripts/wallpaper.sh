#!/usr/bin/env bash
# wallpaper: set the wallpaper for the desktop, lock screen and login screen.
#
#   wallpaper <image>   set that image (it fades in)
#   wallpaper next      the next image in ~/Pictures/Wallpapers
#   wallpaper           show which one is set
#
# To browse: `imv ~/Pictures/Wallpapers`, then Enter sets the one you're on (imv/config).
#
# The desktop is drawn by awww, which loads the new image before fading to it (no gap).
# hypr/hyprlock.conf reads the chosen image from ~/.cache/wallpaper/current.conf.
# The login screen (SDDM) can't read your home folder, so a blurred copy goes in
# /usr/share/backgrounds/dotfiles/, a folder install.sh makes and gives to you.
set -euo pipefail

DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
FALLBACK=/usr/share/hypr/wall2.png      # Hyprland's own, used until you pick one
STATE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper/current.conf"
LOGIN_DIR=/usr/share/backgrounds/dotfiles

current() { [[ -f $STATE ]] && sed -n 's/^\$wallpaper = //p' "$STATE" || true; }

# set_wallpaper <image> [transition]
set_wallpaper() {
  local img
  img="$(realpath -e "$1" 2>/dev/null)" || { echo "No such image: $1" >&2; exit 1; }

  mkdir -p "$(dirname "$STATE")"
  printf '$wallpaper = %s\n' "$img" > "$STATE"

  awww img "$img" --transition-type "${2:-fade}" >/dev/null 2>&1 \
    || echo "awww isn't running: the desktop changes at your next login" >&2

  # Blurred, dimmed copy for the login screen, in the background (takes a few seconds)
  if [[ -w $LOGIN_DIR ]] && command -v magick >/dev/null; then
    { magick "$img" -resize 2560x -blur 0x8 -evaluate multiply 0.6 -brightness-contrast 0x-10 \
        -quality 92 "$LOGIN_DIR/.login.tmp.jpg" \
      && mv -f "$LOGIN_DIR/.login.tmp.jpg" "$LOGIN_DIR/login.jpg"; } >/dev/null 2>&1 &
  fi
}

next() {
  local all cur i=0 j
  mapfile -t all < <(find "$DIR" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | sort)
  (( ${#all[@]} )) || { echo "No images in $DIR" >&2; exit 1; }
  cur="$(current)"
  for j in "${!all[@]}"; do
    [[ ${all[j]} == "$cur" ]] && i=$(( (j + 1) % ${#all[@]} ))
  done
  set_wallpaper "${all[i]}"
}

# At login (hypr/hyprland.lua) and from install.sh: keep the last pick, or Hyprland's own
init() {
  local cur _
  cur="$(current)"
  [[ -f $cur ]] || cur="$FALLBACK"
  [[ -f $cur ]] || exit 0
  for _ in {1..50}; do awww query >/dev/null 2>&1 && break; sleep 0.1; done   # wait for awww-daemon
  set_wallpaper "$cur" none 2>/dev/null
  wait   # let the login copy finish
}

case "${1:-}" in
  "")        cur="$(current)"; [[ -n $cur ]] && echo "$cur" || echo "none set: using Hyprland's default" ;;
  next)      next ;;
  init)      init ;;
  -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//' ;;
  *)         set_wallpaper "$1" ;;
esac
