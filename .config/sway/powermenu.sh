#!/usr/bin/env bash
set -euo pipefail

# Wait for foot to settle after fractional-scale configure, then enforce size & center
sleep 0.06
swaymsg '[app_id="power-menu"] border pixel 2, resize set 520 px 300 px, move position center' >/dev/null 2>&1 || true

fzf_colors=$(
  python3 -c '
import json, os
p = os.path.expanduser("~/.config/sway/current-theme.json")
d = {"fg":"#f4decd","bg":"#141514","accent":"#ef934d","on_accent":"#0f0f0f","muted":"#a89f91"}
try:
    with open(p) as f: d.update(json.load(f))
except Exception: pass
print(f"fg:{d[\"fg\"]},bg:{d[\"bg\"]},hl:{d[\"accent\"]},fg+:{d[\"on_accent\"]},bg+:{d[\"accent\"]},hl+:{d[\"on_accent\"]},prompt:{d[\"accent\"]},pointer:{d[\"on_accent\"]},info:{d[\"muted\"]},border:{d[\"accent\"]}")
'
)

choice=$(
  printf "shutdown\nreboot\nsuspend\nhibernate\nlogout\n" |
    fzf --reverse --no-scrollbar --padding 1,3 --prompt 'Power Menu: ' \
        --color="${fzf_colors}" || true
)

case "${choice}" in
  logout) swaymsg exit ;;
  suspend) systemctl suspend ;;
  hibernate) systemctl hibernate ;;
  reboot) systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac
