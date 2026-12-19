#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql and Bun; PostgreSQL 17 for on_error, 15 or later otherwise).
set -uo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
bun --version | sed 's/^/bun /'
echo "### plain Postgres (schema sqldemo)"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## sql/setup.sql"; psql "$DATABASE_URL" -X -e -f sql/setup.sql 2>&1
echo "## src/load-sql.ts (postgres.js, 100,000 rows, same machine as the server)"; bun src/load-sql.ts 2>&1
echo "## sql/make-files.sh"; ./sql/make-files.sh
echo "## sql/safe.sql"; psql "$DATABASE_URL" -X -e -f sql/safe.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"
echo "### OKModel"
bunx okm migrate apply 2>&1 | grep -v -e '^config: '
echo "## src/load-okm.ts"; bun src/load-okm.ts 2>&1
rm -rf data
