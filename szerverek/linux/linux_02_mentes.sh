#!/bin/bash
set -euo pipefail

DATUM=$(date +%Y-%m-%d_%H%M)
CEL="/backup/boxflow"
MEGORZES_NAP=14
DB_NEV="boxflow"

mkdir -p "$CEL"

mysqldump --single-transaction "$DB_NEV" | gzip > "$CEL/db_${DATUM}.sql.gz"

tar -czf "$CEL/web_${DATUM}.tar.gz" /var/www/boxflow /etc/nginx/sites-available

if mountpoint -q /mnt/dc01_mentes; then
    rsync -a "$CEL/" /mnt/dc01_mentes/BP-LINSRV/
fi

find "$CEL" -type f -mtime +"$MEGORZES_NAP" -delete

echo "$(date '+%F %T') Mentes kesz: db_${DATUM}.sql.gz, web_${DATUM}.tar.gz"
