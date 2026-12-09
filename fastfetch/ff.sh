#!/usr/bin/env bash
# Bird logo with a shimmer sweep, next to fastfetch.
#   ff.sh       -> one sweep, then fastfetch
#   ff.sh -l    -> fastfetch, then the shimmer keeps repeating; press any key to stop
dir="${FF_DIR:-$HOME/.dotfiles/fastfetch}"
grad=("0;245;255" "0;206;255" "0;168;255" "0;129;255" "0;90;255" "35;82;255" "70;75;255" "105;68;255" "140;60;255")
speed=0.03      # seconds per frame
pause=1.5       # seconds between sweeps in loop mode

mapfile -t art < "$dir/logo_plain.txt"
n=${#art[@]}

# Build one frame with the glow band centred on row $1, then move back to the top
frame() {
  local band=$1 out="" i d c
  for ((i=0; i<n; i++)); do
    d=$(( i - band )); (( d < 0 )) && d=$(( -d ))
    if   (( d == 0 )); then c="255;255;255"
    elif (( d <= 2 )); then c="170;250;255"
    else c="${grad[$(( i * 9 / n ))]}"; fi
    out+=$'\e[38;2;'"$c"'m'"${art[i]}"$'\e[0m\n'
  done
  printf '%s\e[%dA' "$out" "$n"
}

# One sweep; returns 1 early if a key was pressed (loop mode only)
sweep() {
  local band
  for ((band=-3; band<=n+3; band+=2)); do
    frame "$band"
    if [[ $loop ]]; then read -rsn1 -t "$speed" && return 1; else sleep "$speed"; fi
  done
}

run_fastfetch() {
  fastfetch --pipe false --logo "$dir/logo.txt" --logo-type file \
    --logo-color-1 "${grad[0]}" --logo-color-2 "${grad[1]}" --logo-color-3 "${grad[2]}" \
    --logo-color-4 "${grad[3]}" --logo-color-5 "${grad[4]}" --logo-color-6 "${grad[5]}" \
    --logo-color-7 "${grad[6]}" --logo-color-8 "${grad[7]}" --logo-color-9 "${grad[8]}"
}

[[ $1 == -l ]] && loop=1
printf '\e[?25l'

if [[ ! $loop ]]; then
  sweep
  printf '\e[?25h'
  run_fastfetch
  exit
fi

# Loop mode: print fastfetch once, then keep redrawing just the bird on the left.
# The bird's rows are all the same width, so redrawing them leaves the info untouched.
info=$(run_fastfetch)
printf '%s\n' "$info"
total=$(printf '%s\n' "$info" | wc -l)

finish() { frame -99; printf '\e[%dB\e[?25h' "$total"; exit; }
trap finish INT TERM

printf '\e[%dA' "$total"                 # jump up to the bird's top row
while sweep && ! read -rsn1 -t "$pause"; do :; done
finish
