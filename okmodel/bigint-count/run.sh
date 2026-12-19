#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql; PostgreSQL 15 or later).
set -euo pipefail
cd "$(dirname "$0")"
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
echo "bun $(bun --version)"
echo "## aggregate types"
psql "$DATABASE_URL" -X -e -f sql/count-types.sql 2>&1
echo "## drivers"
psql "$DATABASE_URL" -Xq -c "create table demo_orders (id bigint generated always as identity primary key, customer text not null, cents bigint not null)" \
  -c "insert into demo_orders (customer, cents) values ('Ali', 1250), ('Ali', 800), ('Bob', 4500)"
bun src/drivers.ts
# okm migrate apply wants an empty public schema.
psql "$DATABASE_URL" -Xqc "drop table demo_orders"
echo "## okm migrate apply"
bunx okm migrate apply
echo "## okmodel"
bun src/demo.ts
