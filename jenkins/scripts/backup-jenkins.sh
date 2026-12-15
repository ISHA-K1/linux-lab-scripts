#!/bin/bash

set -euo pipefail
umask 077

BACKUP_DIR="$HOME/jenkins-backups"
DATA_DIR="$HOME/jenkins-data"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_FILE="$BACKUP_DIR/jenkins-backup-$DATE.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "Starting Jenkins backup: $(date)"

docker stop jenkins-master

trap 'docker start jenkins-master' EXIT

tar -czf "$BACKUP_FILE.tmp" \
    -C "$DATA_DIR" .

mv "$BACKUP_FILE.tmp" "$BACKUP_FILE"

echo "Backup created: $BACKUP_FILE"

ls -lh "$BACKUP_FILE"

echo "Backup completed: $(date)"
