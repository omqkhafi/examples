#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
# The plain-SQL scripts run in their own schema, because okm migrate apply wants an empty public schema.
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## starting row"
psql "$DATABASE_URL" -XAtq -f sql/setup.sql 2>/dev/null
psql "$DATABASE_URL" -X -c "select credits, prefs, tags from accounts where id = 1"
echo "## lost updates: read-modify-write in two sessions"
./sql/pair.sh "credits: read, then write credits = <read> + 1" sql/rmw-credits.sql sql/rmw-credits.sql
./sql/pair.sh "prefs: A sets theme, B sets lang, each on the document it read" sql/rmw-prefs-theme.sql sql/rmw-prefs-lang.sql
./sql/pair.sh "tags: A appends vip, B appends beta, each to the array it read" sql/rmw-tags-vip.sql sql/rmw-tags-beta.sql
echo "## atomic updates: the new value is computed from the stored row"
./sql/pair.sh "credits + 1, jsonb_set, array_append (A holds its lock 1 s)" sql/atomic-a.sql sql/atomic-b.sql
echo "## read-modify-write with select ... for update"
./sql/pair.sh "for update" sql/forupdate-credits.sql sql/forupdate-credits.sql
echo "## read-modify-write under repeatable read"
./sql/pair.sh "repeatable read" sql/rr-credits.sql sql/rr-credits.sql
echo "## jsonb and array edges"
psql "$DATABASE_URL" -X -e -f sql/caveats.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"
echo "## okm migrate apply"
bunx okm migrate apply
echo "## okmodel demo"
bun src/demo.ts
echo "## probe: set operators (backlog evidence)"
bun src/probe-set.ts
