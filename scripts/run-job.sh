#!/usr/bin/env bash
# run-job.sh <job-name> <command-path>
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

LOG_DIR="${LOG_DIR:-${BASE_DIR}/logs}"
LOG_FORMAT="${LOG_FORMAT:-text}"

JOB_NAME="${1:?usage: run-job.sh <job-name> <command-path>}"
COMMAND_PATH="${2:?usage: run-job.sh <job-name> <command-path>}"

JOB_SCRIPT="${BASE_DIR}/${COMMAND_PATH}"
if [[ ! -f "${JOB_SCRIPT}" ]]; then
  echo "[FATAL] job script not found: ${JOB_SCRIPT}" >&2
  exit 1
fi

mkdir -p "${LOG_DIR}"

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
SAFE_NAME="${JOB_NAME//[^a-zA-Z0-9._-]/_}"
LOG_FILE="${LOG_DIR}/${SAFE_NAME}_${TIMESTAMP//[:\/]/-}.log"

log_write() {
  local level="$1"; shift
  local msg="$*"
  if [[ "${LOG_FORMAT}" == "json" ]]; then
    printf '{"timestamp":"%s","level":"%s","job":"%s","message":"%s"}\n' \
      "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "${level}" "${JOB_NAME}" "${msg}"
  else
    printf "[%s] [%-5s] [%s] %s\n" \
      "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "${level}" "${JOB_NAME}" "${msg}"
  fi
}

START_EPOCH="$(date +%s)"

log_write "INFO" "START — command: ${COMMAND_PATH}"
chmod +x "${JOB_SCRIPT}"

EXIT_CODE=0
bash "${JOB_SCRIPT}" >>"${LOG_FILE}" 2>&1 || EXIT_CODE=$?

END_EPOCH="$(date +%s)"
DURATION=$(( END_EPOCH - START_EPOCH ))

if [[ "${EXIT_CODE}" -eq 0 ]]; then
  log_write "INFO" "DONE — exit=0 duration=${DURATION}s"
else
  log_write "ERROR" "FAIL — exit=${EXIT_CODE} duration=${DURATION}s log=${LOG_FILE}"
fi

exit "${EXIT_CODE}"
