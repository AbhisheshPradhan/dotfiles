#!/usr/bin/env bash
# wallpaper.sh: set the wallpaper for the desktop, lock screen and login screen.
#
#   wallpaper pick       choose one from a rofi list with previews (Super+W)
#   wallpaper <image>    set that image
#   wallpaper next       the next image in the folder
#   wallpaper init       make sure one is set (run at login and by install.sh)
#
# Add images by dropping them in ~/Pictures/Wallpapers (png, jpg, webp). The default
# wallpaper in ~/.dotfiles/wallpapers is always in the list too, so a new machine has one.
#
# How it fits together:
#   - The chosen image is saved as `$wallpaper = <path>` in ~/.cache/wallpaper/current.conf.
#     hypr/hyprpaper.conf and hypr/hyprlock.conf both `source` that file.
#   - hyprpaper is told over IPC, so the desktop changes straight away.
#   - The login screen (SDDM) can't read your home folder, so a blurred copy goes in
#     /usr/share/backgrounds/dotfiles/, a folder install.sh makes and gives to you.
set -euo pipefail

DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"     # your collection (not in git)
DEFAULT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)/wallpapers"   # the repo's default
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper"
STATE="$CACHE/current.conf"
THUMBS="$CACHE/thumbs"
LOGIN_DIR=/usr/share/backgrounds/dotfiles
LOGIN="$LOGIN_DIR/login.jpg"

mkdir -p "$CACHE" "$THUMBS"

have() { command -v "$1" >/dev/null 2>&1; }

images() {
  local d
  for d in "$DIR" "$DEFAULT_DIR"; do
    [[ -d $d ]] || continue
    find "$d" -maxdepth 1 -type f \
      \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort
  done
}

current() { [[ -f $STATE ]] && sed -n 's/^\$wallpaper = //p' "$STATE"; }

# Blurred, dimmed copy for the login screen. Runs in the background: it takes a few seconds.
login_copy() {
  [[ -d $LOGIN_DIR && -w $LOGIN_DIR ]] && have magick || return 0
  (
    magick "$1" -resize 2560x -blur 0x8 -evaluate multiply 0.6 -brightness-contrast 0x-10 \
      -quality 92 "$LOGIN_DIR/.login.tmp.jpg" && mv -f "$LOGIN_DIR/.login.tmp.jpg" "$LOGIN"
  ) >/dev/null 2>&1 &
}

set_wallpaper() {
  local img out
  img="$(realpath "$1" 2>/dev/null)" && [[ -f $img ]] || { echo "No such image: $1" >&2; exit 1; }

  printf '$wallpaper = %s\n' "$img" > "$STATE"

  if pgrep -x hyprpaper >/dev/null; then
    # Current hyprpaper takes "monitor, path, fit_mode"; older versions used `reload`.
    out="$(hyprctl hyprpaper wallpaper ",$img,cover" 2>&1 || true)"
    [[ $out == *ok* ]] || hyprctl hyprpaper reload ",$img" >/dev/null 2>&1 || true
  fi

  login_copy "$img"
}

# Small cached preview for the rofi list (big PNGs are slow to load as icons)
thumb() {
  local t="$THUMBS/$(basename "$1").png"
  if [[ ! -f $t || $1 -nt $t ]]; then
    have magick || return 1
    magick "$1" -thumbnail 320x180^ -gravity center -extent 320x180 "$t" 2>/dev/null || return 1
  fi
  printf '%s' "$t"
}

pick() {
  local all cur img name t i
  mapfile -t all < <(images)
  (( ${#all[@]} )) || { echo "No images in $DIR" >&2; exit 1; }
  cur="$(current || true)"
  i="$(
    for img in "${all[@]}"; do
      name="$(basename "$img")"
      t="$(thumb "$img" || true)"
      [[ $img == "$cur" ]] && name="$name  (current)"
      printf '%s\0icon\x1f%s\n' "$name" "${t:-$img}"
    done | rofi -dmenu -i -show-icons -format i -p Wallpaper \
      -theme-str 'element-icon { size: 5em; } listview { lines: 5; } window { width: 640px; }'
  )" || exit 0   # Esc closes rofi without changing anything
  [[ $i =~ ^[0-9]+$ ]] || exit 0
  set_wallpaper "${all[i]}"
}

next() {
  local all cur i=0 j
  mapfile -t all < <(images)
  (( ${#all[@]} )) || { echo "No images in $DIR" >&2; exit 1; }
  cur="$(current || true)"
  for j in "${!all[@]}"; do
    [[ ${all[j]} == "$cur" ]] && i=$(( (j + 1) % ${#all[@]} ))
  done
  set_wallpaper "${all[i]}"
}

init() {
  local cur all
  cur="$(current || true)"
  if [[ -z $cur || ! -f $cur ]]; then
    mapfile -t all < <(images)   # (not `| head`: that ends the pipe early and trips pipefail)
    (( ${#all[@]} )) || { echo "No images in $DIR or $DEFAULT_DIR" >&2; exit 1; }
    set_wallpaper "${all[0]}"
  elif [[ ! -f $LOGIN ]]; then
    login_copy "$cur"
  fi
}

case "${1:-pick}" in
  pick)    pick ;;
  next)    next ;;
  init)    init ;;
  -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//' ;;
  *)       set_wallpaper "$1" ;;
esac

wait   # let the login-screen copy finish
