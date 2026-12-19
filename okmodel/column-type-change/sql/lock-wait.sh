#!/usr/bin/env bash
# While ALTER COLUMN ... TYPE bigint rewrites the table, a plain SELECT on it waits.
set -euo pipefail
T0=$(date +%s.%N)
say() { awk -v t0="$T0" -v now="$(date +%s.%N)" -v msg="$*" 'BEGIN { printf "[%5.2fs] %s\n", now - t0, msg }'; }
say "A: alter table orders alter column id type bigint"
( PGAPPNAME=alter psql "$DATABASE_URL" -Xq -c "alter table orders alter column id type bigint" && say "A: done" ) &
a=$!
sleep 0.5
psql "$DATABASE_URL" -XAt -c "select 'locks held by alter on orders: ' || string_agg(mode, ', ' order by mode) from pg_locks l join pg_stat_activity s using (pid) where s.application_name = 'alter' and l.relation = 'orders'::regclass and l.granted"
say "B: select count(*) from orders where id = 42"
PGAPPNAME=reader psql "$DATABASE_URL" -XAt -c "select count(*) from orders where id = 42" | sed 's/^/B: count = /'
say "B: done"
wait $a
psql "$DATABASE_URL" -XAt -c "select 'id is now ' || format_type(atttypid, atttypmod) from pg_attribute where attrelid = 'orders'::regclass and attname = 'id'"
