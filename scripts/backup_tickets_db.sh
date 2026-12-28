#!/usr/bin/env bash
# ==============================================================================
# Script Name : backup-tickets-db.sh
# Purpose     : Creates a consistent, compressed, checksum-verified backup of
#               the osTicket MariaDB database (osticket_db) with retention cleanup.
# Environment : TKT01-Ubuntu (192.168.10.20) — osTicket v1.18.5 / MariaDB
# Author      : Promise O. Imafidon (Corp IT Help Desk Lab)
# Version     : 1.0
# Last Tested : 2026-12-27
# Security    : Restrictive umask (077); zero plaintext passwords on CLI.
#               Use ~/.my.cnf (chmod 600) for unattended/cron runs.
# ==============================================================================

set -euo pipefail
umask 077

# --- Configuration (override via environment variables if needed) -------------
DB_NAME="${DB_NAME:-osticket_db}"
DB_USER="${DB_USER:-osticket_user}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-14}"
MY_CNF="${MY_CNF:-$HOME/.my.cnf}"

TIMESTAMP="$(date -u +'%Y-%m-%d_%H%M%SZ')"
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql.gz"
TMP_FILE="${BACKUP_FILE}.tmp"
CHECKSUM_FILE="${BACKUP_FILE}.sha256"
LOG_FILE="${BACKUP_DIR}/backup-tickets-db.log"

log() {
    printf '[%s] %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')" "$*" | tee -a "$LOG_FILE"
}

cleanup() {
    if [[ -f "$TMP_FILE" ]]; then
        rm -f "$TMP_FILE"
        log "WARN: Removed incomplete temporary file: $TMP_FILE"
    fi
}
trap cleanup EXIT

# --- Pre-flight Checks --------------------------------------------------------
mkdir -p "$BACKUP_DIR"

if ! command -v mariadb-dump >/dev/null 2>&1; then
    log "ERROR: mariadb-dump is not installed or not in PATH."
    exit 1
fi

DUMP_ARGS=(
    --single-transaction
    --quick
    --routines
    --triggers
    --events
)

if [[ -f "$MY_CNF" ]]; then
    # Enforce strict permissions on the credential file before reading it.
    PERM="$(stat -c '%a' "$MY_CNF")"
    if [[ "$PERM" != "600" && "$PERM" != "400" ]]; then
        log "ERROR: $MY_CNF permissions are $PERM (expected 600 or 400). Refusing to continue."
        exit 1
    fi
    DUMP_ARGS=("--defaults-extra-file=${MY_CNF}" "${DUMP_ARGS[@]}")
    log "INFO: Using credentials file ${MY_CNF} for ${DB_NAME}."
else
    DUMP_ARGS+=("-u" "$DB_USER" "-p")
    log "INFO: No ${MY_CNF} found; prompting interactively for ${DB_USER} password."
fi

# --- Execute Consistent Backup ------------------------------------------------
log "INFO: Starting backup of database '${DB_NAME}' -> ${BACKUP_FILE}"

mariadb-dump "${DUMP_ARGS[@]}" "$DB_NAME" | gzip -c > "$TMP_FILE"

# --- Integrity & Non-Empty Verification ---------------------------------------
if [[ ! -s "$TMP_FILE" ]]; then
    log "ERROR: Backup output is empty."
    exit 1
fi

gzip -t "$TMP_FILE"
mv -f "$TMP_FILE" "$BACKUP_FILE"
sha256sum "$BACKUP_FILE" > "$CHECKSUM_FILE"

BACKUP_SIZE="$(du -h "$BACKUP_FILE" | cut -f1)"
log "OK: Backup verified (${BACKUP_SIZE}) and checksum written to ${CHECKSUM_FILE}"

# --- Retention Cleanup --------------------------------------------------------
DELETED_COUNT=0
while IFS= read -r -d '' old_file; do
    rm -f "$old_file"
    DELETED_COUNT=$((DELETED_COUNT + 1))
done < <(find "$BACKUP_DIR" -maxdepth 1 -type f \( -name "${DB_NAME}_*.sql.gz" -o -name "${DB_NAME}_*.sql.gz.sha256" \) -mtime "+${RETENTION_DAYS}" -print0)

log "INFO: Retention policy (${RETENTION_DAYS} days) removed ${DELETED_COUNT} expired file(s)."
log "DONE: Backup job completed successfully."