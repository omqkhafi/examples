#!/usr/bin/env bash
# worker holds row 1 in an open transaction; api and report wait behind it; other touches row 2.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
q setup -f setup.sql
timed() { # app sql
  local s out line; s=$(date +%s.%N)
  out=$(q "$1" -At -c "$2" 2>&1 | tr '\n' ' ')
  line=$(say "$1 finished after $(awk -v s="$s" -v e="$(date +%s.%N)" 'BEGIN{printf "%.2f", e-s}')s: ${out}")
  echo "$line"
}
q worker -At <<'SQL' > /dev/null 2>&1 &
begin;
update orders set status = 'paid' where id = 1;
\! sleep 10
commit;
SQL
holder=$!
sleep 0.3
say "api: update orders set status = 'cancelled' where id = 1"
timed api "update orders set status = 'cancelled' where id = 1 returning 'order 1 ' || status" &
sleep 0.2
say "report: select … for update where id = 1"
timed report "select id, status from orders where id = 1 for update" &
sleep 0.2
timed other "update orders set status = 'paid' where id = 2 returning 'order 2 ' || status"
sleep 0.8
say "who is waiting, and on whom"
q show -f who-blocks.sql
say "root blocker"
q show -f root.sql
say "locks"
q show -f locks.sql
worker=$(q show -Atc "select pid from pg_stat_activity where application_name = 'worker'")
say "pg_cancel_backend(worker)"
q show -Atc "select 'cancel sent: ' || pg_cancel_backend($worker)"
sleep 0.5
q show -Atc "select 'worker state after cancel: ' || state || ', api still waiting: ' || (select count(*) from pg_stat_activity where application_name = 'api' and wait_event_type = 'Lock')::text from pg_stat_activity where pid = $worker"
say "pg_terminate_backend(worker)"
q show -Atc "select 'terminate sent: ' || pg_terminate_backend($worker)"
sleep 0.3
kill $holder 2>/dev/null
wait
q show -Atc "select 'order 1: ' || status from orders where id = 1"
