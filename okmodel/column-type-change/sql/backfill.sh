#!/usr/bin/env bash
# Step 2: backfill in batches of 50,000 ids. Each batch is its own transaction (one psql -c per batch).
set -euo pipefail
batch=50000
max=$(psql "$DATABASE_URL" -XAtc "select max(id) from orders")
# A reader runs every 0.1 s during the backfill and records its slowest response.
( worst=0; while [ ! -f /tmp/h2-backfill-done.$$ ]; do
    t=$(date +%s%N); psql "$DATABASE_URL" -XAtqc "select count(*) from orders where id = 42" >/dev/null
    ms=$(( ($(date +%s%N) - t) / 1000000 )); [ "$ms" -gt "$worst" ] && worst=$ms; sleep 0.1
  done; echo "reader during backfill: slowest response $worst ms" ) &
reader=$!
start=$(date +%s.%N)
from=0; n=0; longest=0
while [ "$from" -lt "$max" ]; do
  t0=$(date +%s%N)
  psql "$DATABASE_URL" -XAtqc "update orders set id_new = id where id > $from and id <= $((from + batch)) and id_new is null"
  ms=$(( ($(date +%s%N) - t0) / 1000000 ))
  [ "$ms" -gt "$longest" ] && longest=$ms
  from=$((from + batch)); n=$((n + 1))
done
awk -v s="$start" -v e="$(date +%s.%N)" -v n="$n" -v l="$longest" 'BEGIN { printf "backfill: %d batches, %.1f s in total, longest batch %d ms\n", n, e - s, l }'
touch /tmp/h2-backfill-done.$$; wait $reader; rm -f /tmp/h2-backfill-done.$$
psql "$DATABASE_URL" -XAtc "select 'rows still missing id_new: ' || count(*) from orders where id_new is null"
