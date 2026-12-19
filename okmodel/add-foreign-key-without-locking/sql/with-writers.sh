#!/usr/bin/env bash
# with-writers.sh "<migration SQL>": runs the migration statement and, 0.3 s after it starts,
# one insert into orders and one update of customers from two other sessions. Prints how long each waited.
set -uo pipefail
stmt=$1
writer() { # writer <label> <sql>
  sleep 0.3
  local t0 t1 out
  t0=$(date +%s.%N)
  out=$(psql "$DATABASE_URL" -XAtq -c "$2" 2>&1)
  t1=$(date +%s.%N)
  awk -v a="$t0" -v b="$t1" -v l="$1" -v o="$out" 'BEGIN { printf "%s waited %.2f s %s\n", l, b - a, o }'
}
writer "insert into orders:   " "insert into orders (customer_id, total) values (42, 19.99)" > /tmp/f2_w1.$$ &
w1=$!
writer "update customers:     " "update customers set name = 'Ali' where id = 42" > /tmp/f2_w2.$$ &
w2=$!
psql "$DATABASE_URL" -X -e -c '\timing on' -c "$stmt" 2>&1 | grep -v '^Timing is on'
wait $w1 $w2
cat /tmp/f2_w1.$$ /tmp/f2_w2.$$; rm -f /tmp/f2_w1.$$ /tmp/f2_w2.$$
