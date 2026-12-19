#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
# sql/visibility.sh is separate: it needs a superuser (see evidence/visibility.pg17.log).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
echo "## a row lock held by an idle transaction"
./sql/blocking.sh
psql "$DATABASE_URL" -Xqc "drop table orders"
echo "## okm migrate apply"
bunx okm migrate apply
echo "## okmodel"
bun src/okm-demo.ts
