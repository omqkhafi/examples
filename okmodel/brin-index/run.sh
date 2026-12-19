#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo" 2>/dev/null
export PGOPTIONS='-c search_path=sqldemo'
echo "## setup: 2,000,000 rows in time order, and the same rows shuffled"
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f sql/setup.sql 2>&1 | grep -v '^INSERT\|^CREATE\|^VACUUM'
echo "## btree on created_at"
psql "$DATABASE_URL" -X -e -f sql/btree.sql 2>&1
echo "## brin on created_at"
psql "$DATABASE_URL" -X -e -f sql/brin.sql 2>&1
echo "## brin on the shuffled table"
psql "$DATABASE_URL" -X -e -f sql/shuffled.sql 2>&1
echo "## rows added after the index was built"
psql "$DATABASE_URL" -X -e -f sql/nosummary.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade" 2>/dev/null
echo "## okm generate + migrate apply"
rm -rf migrations .okm
bunx okm check 2>&1
bunx okm generate init 2>&1
bunx okm migrate apply 2>&1
psql "$DATABASE_URL" -Xq -f sql/seed-okm.sql
echo "## okmodel read and its plan"
bun src/demo.ts 2>&1
