#!/usr/bin/env bash
set -Eeuo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SCHEDULES_FILE="${SCHEDULES_FILE:-${BASE_DIR}/schedules.yaml}"
CRONTAB_OUTPUT="${CRONTAB_OUTPUT:-${BASE_DIR}/crontab/scheduler.crontab}"

if [[ ! -f "${SCHEDULES_FILE}" ]]; then
  echo "[FATAL] schedules.yaml not found" >&2
  exit 1
fi

if ! command -v yq &>/dev/null; then
  echo "[FATAL] yq is not installed" >&2
  exit 1
fi

mkdir -p "$(dirname "${CRONTAB_OUTPUT}")"

JOB_COUNT=$(yq '.jobs | length' "${SCHEDULES_FILE}")

if [[ "${JOB_COUNT}" -eq 0 ]]; then
  echo "[WARN] no jobs defined" >&2
  echo "# empty crontab" > "${CRONTAB_OUTPUT}"
  exit 0
fi

cat > "${CRONTAB_OUTPUT}" <<EOF
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
BASE_DIR=${BASE_DIR}
LOG_DIR=${LOG_DIR:-${BASE_DIR}/logs}
RUNNER=${BASE_DIR}/scripts/run-job.sh

EOF

JOB_KEYS=$(yq '.jobs | keys | .[]' "${SCHEDULES_FILE}")

for JOB_NAME in ${JOB_KEYS}; do
  SCHEDULE=$(yq ".jobs[\"${JOB_NAME}\"].schedule" "${SCHEDULES_FILE}")
  COMMAND=$(yq ".jobs[\"${JOB_NAME}\"].command" "${SCHEDULES_FILE}")
  ENABLED=$(yq ".jobs[\"${JOB_NAME}\"].enabled // true" "${SCHEDULES_FILE}")

  if [[ "${ENABLED}" != "true" ]]; then
    echo "# [DISABLED] ${JOB_NAME}" >> "${CRONTAB_OUTPUT}"
    echo "# ${SCHEDULE} \${RUNNER} ${JOB_NAME} ${COMMAND} >> \${LOG_DIR}/cron.log 2>&1" >> "${CRONTAB_OUTPUT}"
    echo "" >> "${CRONTAB_OUTPUT}"
    continue
  fi

  cat >> "${CRONTAB_OUTPUT}" <<EOF
# ${JOB_NAME}
${SCHEDULE} \${RUNNER} ${JOB_NAME} ${COMMAND} >> \${LOG_DIR}/cron.log 2>&1

EOF
done

echo "[INFO] generated crontab with ${JOB_COUNT} job(s)"
