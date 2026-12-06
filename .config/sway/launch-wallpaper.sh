#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

(sleep 0.08; swaymsg '[app_id="fsel-wallpaper"] border pixel 2, resize set 1040 px 660 px, move position center' >/dev/null 2>&1 || true) &

wall_dir="$HOME/Wallpapers"
if [[ ! -d "${wall_dir}" ]]; then
  notify-send "Wallpaper" "Directory not found: ${wall_dir}" >/dev/null 2>&1 || true
  exit 0
fi

mapfile -t wallpapers < <(
  find -L "${wall_dir}" -type f \( \
    -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o \
    -iname '*.gif' -o -iname '*.bmp' -o -iname '*.tif' -o -iname '*.tiff' -o \
    -iname '*.jxl' -o -iname '*.avif' \
  \) -printf '%P\n' | LC_ALL=C sort
)

if (( ${#wallpapers[@]} == 0 )); then
  notify-send "Wallpaper" "No wallpapers found in ${wall_dir}" >/dev/null 2>&1 || true
  exit 0
fi

selected=$(
  printf '%s\n' "${wallpapers[@]}" |
    fsel --dmenu -r --only-match \
      --info-size 65 \
      --preview ~/.config/sway/wallpaper-preview.sh || true
)

if [[ -n "${selected}" ]]; then
  img_path="${wall_dir}/${selected}"
  if ! pgrep -x awww-daemon >/dev/null 2>&1; then
    awww-daemon --quiet >/dev/null 2>&1 &
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      awww query >/dev/null 2>&1 && break
      sleep 0.05
    done
  fi
  awww img --resize crop --transition-type fade --transition-duration 0.4 --transition-fps 60 "${img_path}"
fi
