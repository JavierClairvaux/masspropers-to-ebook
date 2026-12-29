#!/usr/bin/env bash
# Rsyncs the masspropers-to-ebook output directory to both encrypted disks on
# this box (media-backup): /mnt/backup1 and /mnt/backup2.
#
# Requires: both LUKS disks unlocked and mounted, and this user able to write
# to both mount points.
set -euo pipefail

REPO_DIR="/home/javier14/Projects/masspropers-to-ebook"
OUTPUT_SRC="${REPO_DIR}/output"
LOG_TAG="masspropers-backup"

BACKUP_TARGETS=("/mnt/backup1" "/mnt/backup2")

log() {
    logger -t "$LOG_TAG" "$*"
    echo "[$(date -Is)] $*"
}

if [ ! -d "$OUTPUT_SRC" ]; then
    log "ERROR: $OUTPUT_SRC does not exist, nothing to back up"
    exit 1
fi

# Refuse to run unless every target is a real mount point and writable,
# so a locked or missing disk can't make us write to the root filesystem.
for TARGET in "${BACKUP_TARGETS[@]}"; do
    if ! mountpoint -q "$TARGET"; then
        log "ERROR: ${TARGET} is not mounted, aborting backup"
        exit 1
    fi
    if [ ! -w "$TARGET" ]; then
        log "ERROR: ${TARGET} is not writable by $(id -un), aborting backup"
        exit 1
    fi
done

FAILED=0
for TARGET in "${BACKUP_TARGETS[@]}"; do
    DEST="${TARGET}/masspropers-output"

    log "starting output rsync to ${DEST}"
    if mkdir -p "$DEST" && rsync -a --delete "$OUTPUT_SRC"/ "$DEST"/; then
        log "output rsync to ${TARGET} succeeded"
    else
        log "ERROR: output rsync to ${TARGET} failed"
        FAILED=1
    fi
done

if [ "$FAILED" -ne 0 ]; then
    log "backup finished with errors"
    exit 1
fi
log "backup complete"
