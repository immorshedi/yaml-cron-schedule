#!/usr/bin/env bash
set -Eeuo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="${LOG_DIR:-${BASE_DIR}/logs}"
CRON_LOG="${LOG_DIR}/cron.log"

echo "[scheduler] starting..."
echo "[scheduler] BASE_DIR=${BASE_DIR}"
echo "[scheduler] LOG_DIR=${LOG_DIR}"

mkdir -p "${LOG_DIR}"

echo "[scheduler] generating crontab..."
bash "${BASE_DIR}/generate-crontab.sh"

CRONTAB_FILE="${BASE_DIR}/crontab/scheduler.crontab"
if [[ ! -f "${CRONTAB_FILE}" ]]; then
  echo "[FATAL] crontab generation failed" >&2
  exit 1
fi

crontab "${CRONTAB_FILE}"
echo "[scheduler] crontab installed:"
crontab -l

echo "[scheduler] starting cron daemon..."
cron

echo "[scheduler] cron is running, tailing logs..."

touch "${CRON_LOG}"
tail -F "${CRON_LOG}" 2>/dev/null &

cleanup() {
  echo ""
  echo "[scheduler] shutting down..."
  kill $(jobs -p) 2>/dev/null || true
  exit 0
}
trap cleanup SIGTERM SIGINT

wait
