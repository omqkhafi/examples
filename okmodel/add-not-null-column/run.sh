#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql and Bun; PostgreSQL 15 or later).
# Part 1 is plain Postgres in a scratch schema. Part 2 is OKModel: release 1 creates orders, release 2 makes region required.
set -uo pipefail
cd "$(dirname "$0")"
root=$(pwd)
# okm <dir> <args...>: run okm in that release folder; drop the "config:" line and Bun's exit banner
okm() { local d=$1; shift; echo "\$ bunx okm $*"; (cd "$d" && bunx okm "$@" 2>&1 | grep -v -e '^config: ' -e '^error: "okm" exited' | sed "s|$PWD/||"; return "${PIPESTATUS[0]}"); }
# scratch <release>: a temp copy of the release without its newest migration, as if it had not been generated yet
scratch() {
  local tmp; tmp=$(mktemp -d)
  cp -r "$1" "$tmp/r"; ln -s "$root/node_modules" "$tmp/node_modules"
  rm -f "$tmp/r/migrations/0002_"*
  echo "$tmp/r"
}
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
bun --version | sed 's/^/bun /'

echo "### plain Postgres (schema sqldemo)"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
for f in add-required expand locks; do
  echo "## sql/$f.sql"
  psql "$DATABASE_URL" -X -e -f "sql/$f.sql" 2>&1
done
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"

echo "### OKModel"
echo "## release 1: create orders (empty)"
okm release-1 migrate apply

echo "## release 2 generated while orders is still empty (a fresh development database)"
dev=$(scratch release-2)
okm "$dev" generate add-region; echo "exit $?"
grep -v -e '^-- class' -e '^-- action' "$dev/migrations/0002_add-region.sql"
okm "$dev" generate add-region --fill "orders.region='unknown'"; echo "exit $?"

echo "## 2,500 orders arrive"
psql "$DATABASE_URL" -Xqc "insert into orders (customer) select 'ali' from generate_series(1, 2500); analyze orders"
echo "## apply of the file generated on the empty database"
okm "$dev" migrate apply; echo "exit $?"
psql "$DATABASE_URL" -XAtc "select 'region column exists: ' || exists (select 1 from information_schema.columns where table_name = 'orders' and column_name = 'region')"
rm -rf "$(dirname "$dev")"

tmp=$(scratch release-2)
echo "## release 2 (before generate): migrate plan"
okm "$tmp" migrate plan add-region; echo "exit $?"
echo "## release 2: generate without --fill"
okm "$tmp" generate add-region; echo "exit $?"
okm "$tmp" generate add-region --json; rc=$?; echo; echo "exit $rc"
echo "## release 2: generate --fill"
okm "$tmp" generate add-region --fill "orders.region='unknown'"; echo "exit $?"
if diff -q "$tmp/migrations/0002_add-region.sql" release-2/migrations/0002_add-region.sql >/dev/null; then
  echo "same as release-2/migrations/0002_add-region.sql"
else
  echo "DIFFERS from release-2/migrations/0002_add-region.sql"; diff "$tmp/migrations/0002_add-region.sql" release-2/migrations/0002_add-region.sql
fi
rm -rf "$(dirname "$tmp")"
echo "## release 2 with .default(\"unknown\") instead: migrate plan"
okm release-2-default migrate plan add-region; echo "exit $?"

echo "## release 2: the committed migration, as plan reads it"
okm release-2 migrate plan add-region; echo "exit $?"
echo "## release 2: apply"
okm release-2 migrate apply; echo "exit $?"
psql "$DATABASE_URL" -X -c "select region, count(*) from orders group by region" -c '\d orders'
psql "$DATABASE_URL" -X -c "insert into orders (customer) values ('bob')" 2>&1
okm release-2 check; echo "exit $?"
