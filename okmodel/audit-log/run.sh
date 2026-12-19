#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
# The plain-SQL scripts run in their own schema, because okm migrate apply wants an empty public schema.
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## the problem: history written by the app"
psql "$DATABASE_URL" -X -e -f sql/problem.sql 2>&1
echo "## the audit trigger"
psql "$DATABASE_URL" -X -e -f sql/audit.sql 2>&1
echo "## bulk update, row vs statement trigger, history index"
psql "$DATABASE_URL" -X -e -f sql/bulk.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"
echo "## okm migrate apply"
bunx okm migrate apply
echo "## okmodel demo"
bun src/demo.ts
