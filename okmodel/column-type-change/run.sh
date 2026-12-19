#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
# The plain-SQL part runs in its own schema, because okm migrate apply wants an empty public schema.
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## setup: 2,000,000 orders"
psql "$DATABASE_URL" -X -q -f sql/setup.sql
echo "## which type changes rewrite the table"
psql "$DATABASE_URL" -X -e -f sql/rewrite-check.sql 2>&1
echo "## the one-statement change: alter column id type bigint, with a reader waiting"
./sql/lock-wait.sh
echo "## expand and contract, on a fresh copy of the table"
psql "$DATABASE_URL" -XAtqc "drop table orders"
psql "$DATABASE_URL" -X -q -f sql/setup.sql
psql "$DATABASE_URL" -X -e -f sql/expand.sql 2>&1
psql "$DATABASE_URL" -X -e -c "insert into orders (customer, total_cents, placed_at) values ('Ali', 500, now()) returning id, id_new"
./sql/backfill.sh
psql "$DATABASE_URL" -X -e -f sql/contract.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"
echo "## OKModel: generate and apply the first schema"
rm -rf migrations .okm
cp src/schema.v1.ts src/schema.ts
bunx okm generate init
bunx okm migrate apply
echo "## OKModel: note varchar(50) -> varchar(200), totalCents integer -> bigint"
cp src/schema.v2.ts src/schema.ts
bunx okm generate widen 2>&1 || echo "(okm generate exited $?)"
bunx okm generate widen --ack OKM1524="orders table is small; maintenance window booked" 2>&1
cat migrations/0002_widen.sql
cp src/schema.v1.ts src/schema.ts
