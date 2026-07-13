#!/usr/bin/env bash
set -Eeuo pipefail

BACKUP_DIR="${BACKUP_DIR:-/app/backups}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-7}"

mkdir -p "${BACKUP_DIR}"

echo "[backup-db] starting backup..."

# TODO: implement backup logic here

find "${BACKUP_DIR}" -name "*.sql*" -mtime +"${BACKUP_RETENTION_DAYS}" -delete 2>/dev/null || true

echo "[backup-db] done."
