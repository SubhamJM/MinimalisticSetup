#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Enforce size & center asynchronously after fractional-scale configure without delaying fsel
(sleep 0.08; swaymsg '[app_id="fsel-launcher"] border pixel 2, resize set 1040 px 660 px, move position center' >/dev/null 2>&1 || true) &

exec fsel -r -d --desktop-icons=preview --icon-position left --icon-preview-width 18
