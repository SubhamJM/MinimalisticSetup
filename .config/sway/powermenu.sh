#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Wait for foot to settle after fractional-scale configure, then enforce size & center
sleep 0.06
swaymsg '[app_id="power-menu"] border pixel 2, resize set 520 px 300 px, move position center' >/dev/null 2>&1 || true

choice=$(
  printf "shutdown\nreboot\nsuspend\nhibernate\nlogout\n" |
    fsel --dmenu -r --only-match --info-size 0 || true
)

case "${choice}" in
  logout) swaymsg exit ;;
  suspend) systemctl suspend ;;
  hibernate) systemctl hibernate ;;
  reboot) systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac
