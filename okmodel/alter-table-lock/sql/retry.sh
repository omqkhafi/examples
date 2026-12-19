#!/usr/bin/env bash
# Retry the ALTER with a short lock_timeout until the holder is gone.
# Self-contained: no helpers from common.sh. Needs DATABASE_URL and psql.
set -uo pipefail
t0=$(date +%s.%N)
now() { awk -v s="$t0" -v e="$(date +%s.%N)" 'BEGIN { printf "%5.2fs", e - s }'; }
say() { echo "[$(now)] $*"; }

psql "$DATABASE_URL" -Xq <<'SQL'
drop table if exists orders;
create table orders (
  id bigint generated always as identity primary key,
  customer text not null,
  total numeric(10, 2) not null
);
insert into orders (customer, total) select 'ali', 10 from generate_series(1, 1000);
SQL

say "report: idle in transaction for 2.5 s"
PGAPPNAME=report psql "$DATABASE_URL" -Xq <<'SQL' &
begin;
select count(*) as report_rows from orders;
\! sleep 2.5
commit;
SQL
sleep 0.3

for attempt in 1 2 3 4 5 6 7 8 9 10; do
  out=$(psql "$DATABASE_URL" -X -q -Atc "set lock_timeout = '300ms'; alter table orders add column note text" 2>&1)
  if [ -z "$out" ]; then say "attempt $attempt: ALTER TABLE done"; break; fi
  say "attempt $attempt: $out"
  sleep 0.2
done
wait
