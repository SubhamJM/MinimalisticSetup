#!/usr/bin/env bash
set -euo pipefail

selected=$(
  python3 ~/.config/sway/themes.py list --names |
    ~/.config/sway/zenith-menu.sh -p Theme || true
)

if [[ -n "${selected}" ]]; then
  python3 ~/.config/sway/themes.py apply "${selected}"
fi
