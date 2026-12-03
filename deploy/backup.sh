#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

env_value() {
  sed -n "s/^$1=//p" .env 2> /dev/null | tail -n 1 | sed -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}
POSTGRES_USER="${POSTGRES_USER:-$(env_value POSTGRES_USER)}"
POSTGRES_DB="${POSTGRES_DB:-$(env_value POSTGRES_DB)}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-$(env_value BACKUP_RETENTION_DAYS)}"

RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
FILES_VOLUME="${FILES_VOLUME:-opentrpg_files}"

if ! docker volume inspect "$FILES_VOLUME" > /dev/null 2>&1; then
  echo "Volume $FILES_VOLUME does not exist. Check FILES_VOLUME (docker volume ls)." >&2
  exit 1
fi

mkdir -p backups
stamp="$(date +%Y%m%d-%H%M%S)"
db_file="backups/opentrpg-${stamp}.sql.gz"
files_file="backups/files-${stamp}.tgz"

docker compose exec -T postgres pg_dump -U "${POSTGRES_USER:-opentrpg}" "${POSTGRES_DB:-opentrpg}" | gzip > "${db_file}.tmp"
mv "${db_file}.tmp" "$db_file"
echo "Database backup written to $db_file"

docker run --rm \
  -v "${FILES_VOLUME}:/data:ro" \
  -v "$PWD/backups:/backup" \
  alpine:3.20 tar czf "/backup/files-${stamp}.tgz.tmp" -C /data .
mv "${files_file}.tmp" "$files_file"
echo "Files backup written to $files_file"

find backups \( -name 'opentrpg-*.sql.gz' -o -name 'files-*.tgz' \) -mtime "+${RETENTION_DAYS}" -delete
