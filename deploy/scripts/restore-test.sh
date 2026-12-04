#!/usr/bin/env bash
# Restore drill: restores the newest automatic backup into a scratch database on the same server,
# checks it table by table against the live database and measures how long it took. Never touches
# the live database; the scratch database is dropped at the end (--keep leaves it for inspection).
#
# Usage: deploy/scripts/restore-test.sh [--keep] [dump-file]
#   dump-file  defaults to the newest deploy/local/backups/auto/coldguard-*.dump
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENV_FILE="$REPO_ROOT/deploy/local/.env"
BACKUP_DIR="$REPO_ROOT/deploy/local/backups/auto"
SCRATCH_DB="coldguard_restore_check"
SCHEMAS="'asset','telemetry','incident','identity','auditlog','notification'"

KEEP=false
DUMP=""
for arg in "$@"; do
  case "$arg" in
    --keep) KEEP=true ;;
    -h|--help) sed -n '2,8p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *) DUMP="$arg" ;;
  esac
done

env_value() { [[ -f "$ENV_FILE" ]] && grep -E "^$1=" "$ENV_FILE" | head -1 | cut -d= -f2- || true; }
DB_USER="${POSTGRES_USER:-$(env_value POSTGRES_USER)}"; DB_USER="${DB_USER:-coldguard}"
DB_NAME="${POSTGRES_DB:-$(env_value POSTGRES_DB)}"; DB_NAME="${DB_NAME:-coldguard}"

[[ -n "$DUMP" ]] || DUMP="$(ls -1t "$BACKUP_DIR"/coldguard-*.dump 2>/dev/null | head -1 || true)"
[[ -n "$DUMP" && -f "$DUMP" ]] || { echo "ERROR: no backup found in ${BACKUP_DIR#"$REPO_ROOT"/}." >&2; exit 1; }
docker exec coldguard-postgres pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1 \
  || { echo "ERROR: PostgreSQL is not running (container 'coldguard-postgres')." >&2; exit 1; }

psql_on() { docker exec -i coldguard-postgres psql -U "$DB_USER" -d "$1" -v ON_ERROR_STOP=1 -qAt "${@:2}"; }
COUNT_SQL="select table_schema||'.'||table_name,
  (xpath('/row/c/text()', query_to_xml(format('select count(*) as c from %I.%I', table_schema, table_name), false, true, '')))[1]::text::bigint
  from information_schema.tables where table_type='BASE TABLE' and table_schema in ($SCHEMAS) order by 1"

echo "Backup     : ${DUMP#"$REPO_ROOT"/} ($(stat -c %s "$DUMP") bytes)"
echo "Started    : $(date -u +%FT%TZ)"
start=$(date +%s.%N)

psql_on "$DB_NAME" -c "drop database if exists $SCRATCH_DB" -c "create database $SCRATCH_DB"
docker exec -i coldguard-postgres pg_restore -U "$DB_USER" -d "$SCRATCH_DB" --no-owner --exit-on-error < "$DUMP"
restored_at=$(date +%s.%N)

psql_on "$SCRATCH_DB" -c "$COUNT_SQL" > /tmp/restore-check.$$.restored
psql_on "$DB_NAME" -c "$COUNT_SQL" > /tmp/restore-check.$$.live
end=$(date +%s.%N)

# Rows written after the backup make the live count larger; a restored count above live, or a
# missing table, means the restore is not faithful.
echo
printf '%-45s %12s %12s  %s\n' "Table" "Restored" "Live now" "Check"
fail=0; tables=0; rows=0
while IFS='|' read -r table restored; do
  live="$(grep -E "^${table}\|" /tmp/restore-check.$$.live | cut -d'|' -f2 || true)"
  if [[ -z "$live" ]]; then status="MISSING IN LIVE"; fail=1
  elif (( restored <= live )); then status="ok"
  else status="MORE THAN LIVE"; fail=1; fi
  printf '%-45s %12s %12s  %s\n' "$table" "$restored" "${live:--}" "$status"
  tables=$((tables + 1)); rows=$((rows + restored))
done < /tmp/restore-check.$$.restored
live_tables=$(wc -l < /tmp/restore-check.$$.live)
rm -f /tmp/restore-check.$$.restored /tmp/restore-check.$$.live
(( tables == live_tables )) || { echo "Table count differs: restored $tables, live $live_tables"; fail=1; }

[[ "$KEEP" == true ]] || psql_on "$DB_NAME" -c "drop database $SCRATCH_DB"

echo
echo "Tables restored : $tables (live: $live_tables)"
echo "Rows restored   : $rows"
printf 'Restore time    : %.1f s\n' "$(echo "$restored_at - $start" | bc)"
printf 'Total with check: %.1f s\n' "$(echo "$end - $start" | bc)"
echo "Finished        : $(date -u +%FT%TZ)"
if (( fail )); then echo "RESULT: FAILED"; exit 1; fi
echo "RESULT: OK"
