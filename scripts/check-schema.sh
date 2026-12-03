#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${PGHOST:?set PGHOST, PGUSER, PGPASSWORD and PGDATABASE for an empty PostgreSQL database}"
mode=${1:-check}
expected=server/schema/expected-schema.txt
export ConnectionStrings__Default="Host=$PGHOST;Port=${PGPORT:-5432};Database=$PGDATABASE;Username=$PGUSER;Password=$PGPASSWORD"
export App__PublicUrl=https://opentrpg.example.com
dotnet tool restore >/dev/null
(
  cd server
  dotnet ef database update -c CoreSchemaContext -p src/Core/OpenTrpg.Core.Infrastructure -s src/Core/OpenTrpg.Core.Api >/dev/null
  dotnet ef database update -c Dnd5eSchemaContext -p src/Systems/Dnd5e/OpenTrpg.Systems.Dnd5e.Infrastructure -s src/Core/OpenTrpg.Core.Api >/dev/null
)
query() { psql -At -c "$1" | grep -v '__EFMigrationsHistory' | LC_ALL=C sort; }
actual=$(
  echo "# columns"
  query "select table_name||'.'||column_name||' '||data_type||coalesce('('||character_maximum_length||')','')||' '||is_nullable||coalesce(' default '||column_default,'') from information_schema.columns where table_schema='public'"
  echo "# indexes"
  query "select indexdef from pg_indexes where schemaname='public'"
  echo "# constraints"
  query "select conrelid::regclass||' '||conname||' '||pg_get_constraintdef(oid) from pg_constraint where connamespace='public'::regnamespace"
)
if [ "$mode" = update ]; then
  printf '%s\n' "$actual" > "$expected"
  exit 0
fi
diff -u "$expected" <(printf '%s\n' "$actual") || { echo "schema differs from $expected: review the migration, then run scripts/check-schema.sh update" >&2; exit 1; }
