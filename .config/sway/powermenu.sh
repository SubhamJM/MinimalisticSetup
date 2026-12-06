#!/usr/bin/env bash
set -euo pipefail

choice=$(
  printf "shutdown\nreboot\nsuspend\nhibernate\nlogout\n" |
    ~/.config/sway/zenith-menu.sh -p Power || true
)

case "${choice}" in
  logout) swaymsg exit ;;
  suspend) systemctl suspend ;;
  hibernate) systemctl hibernate ;;
  reboot) systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac
