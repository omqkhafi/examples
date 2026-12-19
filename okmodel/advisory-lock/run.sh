#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
echo "## a locked flag in a table, and a crash"
./sql/flag.sh
psql "$DATABASE_URL" -Xqc "drop table job_flags"
./sql/advisory.sh
echo "## postgres.js"
bun src/pool.ts
echo "## okm migrate apply"
bunx okm migrate apply
echo "## okmodel"
bun src/okm-demo.ts
