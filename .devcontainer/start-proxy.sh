#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${PROXY_STATE_DIR:-/tmp/proxy-local}"
PID_FILE="${STATE_DIR}/proxy.pid"
LOG_FILE="${PROXY_LOG_FILE:-${STATE_DIR}/proxy.log}"
USAGE_LOG_FILE="${PROXY_USAGE_LOG_FILE:-${STATE_DIR}/usage.log}"
MIXED_PORT="${PROXY_MIXED_PORT:-8899}"
DASHBOARD_PORT="${PROXY_DASHBOARD_PORT:-8898}"

mkdir -p "${STATE_DIR}"

if [[ -f "${PID_FILE}" ]]; then
  existing_pid="$(cat "${PID_FILE}")"
  if [[ "${existing_pid}" =~ ^[0-9]+$ ]] && kill -0 "${existing_pid}" 2>/dev/null; then
    echo "proxy is already running with PID ${existing_pid}"
    exit 0
  fi
fi

nohup ./proxy \
  --bind 0.0.0.0 \
  --mixed-port "${MIXED_PORT}" \
  --dashboard-bind 0.0.0.0 \
  --dashboard-port "${DASHBOARD_PORT}" \
  --usage-log-file "${USAGE_LOG_FILE}" \
  >"${LOG_FILE}" 2>&1 &

proxy_pid="$!"
echo "${proxy_pid}" >"${PID_FILE}"
echo "proxy started with PID ${proxy_pid}; logs: ${LOG_FILE}"
