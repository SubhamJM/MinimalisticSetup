#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

(sleep 0.08; swaymsg '[app_id="fsel-theme"] border pixel 2, resize set 1040 px 660 px, move position center' >/dev/null 2>&1 || true) &

selected=$(
  python3 ~/.config/sway/themes.py list |
    fsel --dmenu -r --only-match \
      --info-size 40 \
      --with-nth 2 \
      --delimiter $'\t' \
      --preview ~/.config/sway/theme-preview.sh || true
)

if [[ -n "${selected}" ]]; then
  python3 ~/.config/sway/themes.py apply "${selected}"
fi
