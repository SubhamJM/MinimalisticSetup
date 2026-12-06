#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

shell_bin="$HOME/.local/bin/zenith-shell"
sway_tag="${SWAYSOCK##*/}"
sway_tag="${sway_tag%.sock}"

if [[ "${1:-}" != "daemon" && "${1:-}" != "bar" ]]; then
  if [[ -S "${XDG_RUNTIME_DIR:-/tmp}/zenith-menu-${sway_tag:-default}.sock" ]]; then
    exec "${shell_bin}" "$@"
  fi
fi

if [[ "${1:-}" == "bar" ]]; then
  export ZENITH_LOCK_FILE="${ZENITH_LOCK_FILE:-${XDG_RUNTIME_DIR:-/tmp}/zenith-bar-${sway_tag:-default}.lock}"
fi

export ZENITH_SWAY_DIR="${ZENITH_SWAY_DIR:-$HOME/.config/sway}"
intel_icd="/usr/share/vulkan/icd.d/intel_icd.json"

# On hybrid Intel+NVIDIA laptops, prefer Intel Vulkan so GPUI menus open quickly
# without waking the discrete GPU; zenith-shell strips these vars for launched apps.
if [[ -r "${intel_icd}" ]] \
  && [[ ! -v VK_DRIVER_FILES ]] \
  && [[ ! -v VK_ICD_FILENAMES ]] \
  && [[ ! -v VK_ADD_DRIVER_FILES ]] \
  && [[ ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
  for card in /sys/class/drm/card[0-9]*; do
    if [[ -r "${card}/device/vendor" && "$(<"${card}/device/vendor")" == "0x8086" ]]; then
      export ZENITH_VULKAN_ONLY=1
      export VK_DRIVER_FILES="${intel_icd}"
      export __EGL_VENDOR_LIBRARY_FILENAMES=""
      break
    fi
  done
fi

exec "${shell_bin}" "$@"
