#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <app_id> <command...>" >&2
  exit 2
fi

app_id="$1"
shift

lock_dir="${XDG_RUNTIME_DIR:-/tmp}"
lock_file="${lock_dir}/sway-single-${app_id}.lock"

exec 9>"${lock_file}"
if ! flock -n 9; then
  swaymsg "[app_id=\"${app_id}\"] focus" >/dev/null 2>&1 || true
  exit 0
fi

if swaymsg "[app_id=\"${app_id}\"] focus" >/dev/null 2>&1; then
  exit 0
fi

"$@" 9>&- &
child_pid=$!
trap 'kill "${child_pid}" 2>/dev/null || true' INT TERM
wait "${child_pid}" || true
