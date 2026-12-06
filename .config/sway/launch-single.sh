#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <app_id> <command...>" >&2
  exit 2
fi

app_id="$1"
shift

lock_dir="${XDG_RUNTIME_DIR:-/tmp}"
meta_lock="${lock_dir}/sway-fsel-meta.lock"
state_file="${lock_dir}/sway-fsel-active"
all_app_ids=(fsel-launcher fsel-clipboard fsel-theme fsel-wallpaper power-menu)

stop_pid() {
  local pid="$1"
  [[ -z "${pid}" ]] && return 0
  if kill -0 "${pid}" 2>/dev/null; then
    kill -TERM "${pid}" 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      kill -0 "${pid}" 2>/dev/null || return 0
      sleep 0.03
    done
    kill -KILL "${pid}" 2>/dev/null || true
  fi
}

exec 9>"${meta_lock}"
flock 9

prev_app_id=""
prev_pid=""
if [[ -f "${state_file}" ]]; then
  read -r prev_app_id prev_pid <"${state_file}" || true
fi

if [[ -n "${prev_pid}" ]] && kill -0 "${prev_pid}" 2>/dev/null; then
  if [[ "${prev_app_id}" == "${app_id}" ]]; then
    swaymsg "[app_id=\"${app_id}\"] focus" >/dev/null 2>&1 || true
    exit 0
  fi
  swaymsg "[app_id=\"${prev_app_id}\"] kill" >/dev/null 2>&1 || true
  stop_pid "${prev_pid}"
elif [[ -n "${prev_app_id}" ]]; then
  for other in "${all_app_ids[@]}"; do
    if [[ "${other}" != "${app_id}" ]]; then
      swaymsg "[app_id=\"${other}\"] kill" >/dev/null 2>&1 || true
    fi
  done
  if swaymsg "[app_id=\"${app_id}\"] focus" >/dev/null 2>&1; then
    exit 0
  fi
fi

"$@" 9>&- &
child_pid=$!
printf '%s %s\n' "${app_id}" "${child_pid}" >"${state_file}"
exec 9>&-

trap 'swaymsg "[app_id=\"${app_id}\"] kill" >/dev/null 2>&1 || true; stop_pid "${child_pid}"' INT TERM
wait "${child_pid}" || true

exec 9>"${meta_lock}"
flock 9
if [[ -f "${state_file}" ]]; then
  read -r cur_app_id cur_pid <"${state_file}" || true
  if [[ "${cur_app_id}" == "${app_id}" && "${cur_pid}" == "${child_pid}" ]]; then
    rm -f "${state_file}"
  fi
fi
