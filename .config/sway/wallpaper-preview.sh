#!/usr/bin/env bash
set -euo pipefail

item="${1:-${FSEL_PREVIEW_ITEM:-}}"
img_path="$HOME/Wallpapers/${item}"

if [[ -n "${item}" && -f "${img_path}" ]]; then
  exec cat -- "${img_path}"
fi
