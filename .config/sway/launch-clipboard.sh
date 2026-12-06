#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

(sleep 0.08; swaymsg '[app_id="fsel-clipboard"] border pixel 2, resize set 1040 px 660 px, move position center' >/dev/null 2>&1 || true) &

entries=$(cliphist list || true)
if [[ -z "${entries}" ]]; then
  exit 0
fi

selected=$(
  printf '%s\n' "${entries}" |
    fsel --dmenu -r --only-match \
      --info-size 65 \
      --with-nth 2 \
      --delimiter $'\t' \
      --preview ~/.config/sway/clip-preview.sh || true
)

if [[ -n "${selected}" ]]; then
  printf '%s\n' "${selected}" | cliphist decode | wl-copy >/dev/null 2>&1
fi
