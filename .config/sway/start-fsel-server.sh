#!/usr/bin/env bash
set -euo pipefail

pgrep -u "$(id -u)" -f '[k]itty -1 --instance-group fsel' >/dev/null 2>&1 && exit 0
exec kitty -1 --instance-group fsel --start-as=hidden -c ~/.config/sway/kitty-launcher.conf
