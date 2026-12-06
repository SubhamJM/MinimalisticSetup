#!/usr/bin/env bash
set -euo pipefail

entries=$(cliphist list || true)
if [[ -z "${entries}" ]]; then
  exit 0
fi

selected=$(
  printf '%s\n' "${entries}" |
    ~/.config/sway/zenith-menu.sh --clipboard || true
)

if [[ -n "${selected}" ]]; then
  printf '%s\n' "${selected}" | cliphist decode | wl-copy >/dev/null 2>&1
fi
