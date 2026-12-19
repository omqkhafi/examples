#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## setup"
psql "$DATABASE_URL" -Xq -f sql/setup.sql
echo "## any, all, only"
psql "$DATABASE_URL" -X -e -f sql/semantics.sql 2>&1
echo "## plans"
psql "$DATABASE_URL" -X -e -f sql/explain.sql 2>&1
echo "## join table"
psql "$DATABASE_URL" -X -e -f sql/join-table.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"
echo "## OKModel"
rm -rf migrations .okm
bunx okm generate init
cat migrations/0001_init.sql
bunx okm migrate apply
psql "$DATABASE_URL" -Xq -f sql/load-okm.sql
bun src/tags.ts
