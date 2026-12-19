#!/usr/bin/env bash
# Проверка миграций и логики на локальном Postgres 15+ (без Docker и Supabase CLI).
#   supabase/tests/run.sh             — поднять временный Postgres, применить всё, прогнать тесты
#   PGPORT=5432 supabase/tests/run.sh — использовать уже запущенный сервер (БД besh_tashta_test пересоздаётся)
set -euo pipefail
export LC_ALL=C LANG=C
cd "$(dirname "$0")/.."
PORT=${PGPORT:-54329}
DB=${PGDATABASE:-besh_tashta_test}
if ! pg_isready -q -h localhost -p "$PORT" 2>/dev/null; then
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/bt-pg.XXXXXX")
  initdb -D "$TMP" -U postgres -A trust -E UTF8 --locale=C >/dev/null
  trap 'pg_ctl -D "$TMP" -m fast stop >/dev/null 2>&1 || true; rm -rf "$TMP"' EXIT
  pg_ctl -D "$TMP" -o "-p $PORT -k $TMP" -l "$TMP/log" -w start >/dev/null || { cat "$TMP/log"; exit 1; }
fi
PSQL="psql -h localhost -p $PORT -U postgres -v ON_ERROR_STOP=1 -q -X"
$PSQL -d postgres -c "drop database if exists $DB" -c "create database $DB"
$PSQL -d "$DB" -f tests/supabase_stub.sql
for f in migrations/*.sql; do
  echo "→ $f"
  $PSQL -d "$DB" -f "$f"
done
echo "→ seed.sql"
$PSQL -d "$DB" -f seed.sql >/dev/null
echo "→ tests/logic_test.sql"
$PSQL -t -d "$DB" -f tests/logic_test.sql 2>&1 | grep -Ev 'NOTICE:  [^o]|^\s*$|^ ?[a-z_?]+ *$|^-+$|^\(1 row\)|^ *$' | sed 's/.*NOTICE:  //'
