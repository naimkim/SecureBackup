#!/bin/bash
set -e
DB_NAME="ecommerce"
DB_USER="postgres"
BACKUP_DIR="/var/backups/postgresql"
RETENTION_DAYS=7
GPG_RECIPIENT="backup@serverguard.local"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_full_${TIMESTAMP}.sql"
COMPRESSED_FILE="${BACKUP_FILE}.gz"
ENCRYPTED_FILE="${COMPRESSED_FILE}.gpg"
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1" | tee -a "${BACKUP_DIR}/backup.log"
}
log "=== SecureBackup Full Backup Started ==="
AVAILABLE_SPACE=$(df ${BACKUP_DIR} | awk 'NR==2 {print $4}')
if [ ${AVAILABLE_SPACE} -lt 1048576 ]; then
    log "ERROR: Insufficient disk space"
    exit 1
fi
log "Step 1/4: Creating database dump..."
sudo -u postgres pg_dump ${DB_NAME} > ${BACKUP_FILE}
if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -h ${BACKUP_FILE} | cut -f1)
    log "✓ Dump created successfully (${BACKUP_SIZE})"
else
    log "ERROR: pg_dump failed"
    exit 1
fi
log "Step 2/4: Compressing backup..."
gzip ${BACKUP_FILE}
if [ $? -eq 0 ]; then
    COMPRESSED_SIZE=$(du -h ${COMPRESSED_FILE} | cut -f1)
    log "✓ Compressed to ${COMPRESSED_SIZE}"
else
    log "ERROR: Compression failed"
    exit 1
fi
log "Step 3/4: Encrypting backup..."
gpg --batch --yes --encrypt --recipient ${GPG_RECIPIENT} --output ${ENCRYPTED_FILE} ${COMPRESSED_FILE}
if [ $? -eq 0 ]; then
    log "✓ Encrypted successfully"
    rm ${COMPRESSED_FILE}
else
    log "ERROR: Encryption failed"
    exit 1
fi
log "Step 4/4: Cleaning up old backups..."
find ${BACKUP_DIR} -name "*.gpg" -type f -mtime +${RETENTION_DAYS} -delete
OLD_COUNT=$(find ${BACKUP_DIR} -name "*.gpg" -type f | wc -l)
log "✓ Total backups: ${OLD_COUNT}"
ENCRYPTED_SIZE=$(du -h ${ENCRYPTED_FILE} | cut -f1)
log "=== Backup Completed Successfully ==="
log "Final file: ${ENCRYPTED_FILE} (${ENCRYPTED_SIZE})"
exit 0