#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql and Bun; PostgreSQL 15 or later).
# Part 1 is plain Postgres in a scratch schema. Part 2 is okm migrate apply against a held lock.
set -uo pipefail
cd "$(dirname "$0")"
root=$(pwd)
okm() { (cd "$root/release-$1" && shift && bunx okm "$@" 2>&1 | grep -v -e '^config: ' -e '^error: "okm" exited'; return "${PIPESTATUS[0]}"); }
sql() { echo "\$ $1"; psql "$DATABASE_URL" -X -c "$1" 2>&1; }
source sql/common.sh
# holder <seconds>: application "report" reads orders, then stays idle in a transaction
okm_holder() {
  PGAPPNAME=report psql "$DATABASE_URL" -Xq >/dev/null <<SQL &
begin;
select count(*) from orders;
\! sleep $1
commit;
SQL
  sleep 0.3
}

psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
for r in 1 2 3; do (cd "release-$r" && bunx okm build >/dev/null 2>&1); done

echo "### plain Postgres (schema sqldemo)"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo -c client_min_messages=warning'
for f in lock-queue lock-timeout retry timeouts rewrite; do
  echo "## sql/$f.sh"
  "sql/$f.sh"
done
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"

echo "### OKModel"
echo "## release 1: create orders, then 1,000 rows"
okm 1 migrate apply
psql "$DATABASE_URL" -Xqc "insert into orders (customer, qty) select 'ali', 1 from generate_series(1, 1000); analyze orders"

echo "## release 1 app: a report in db.tx() with timeouts.idleInTransaction 500, then 3 s of other work"
t0=$(date +%s.%N)
out=$(mktemp)
(cd release-1 && bun src/report.ts > "$out" 2>&1) & report=$!
until grep -q "report rows" "$out" 2>/dev/null; do sleep 0.05; done
timed "migration: lock table orders in access exclusive mode" migration "begin; lock table orders in access exclusive mode; commit"
wait $report; cat "$out"; rm -f "$out"

echo "## release 2: the plan"
okm 2 migrate plan

echo "## release 2: report holds a lock for 6 s; apply with config lock 500 ms, --lock-wait 3s"
okm_holder 6
okm 2 migrate apply --lock-wait 3s; echo "exit $?"
wait

echo "## the same in --json"
okm_holder 6
out=$(okm 2 migrate apply --lock-wait 3s --json); rc=$?; echo "$out"; echo "exit $rc"
wait

echo "## on a terminal (script gives okm a tty), the holder's last query is shown"
okm_holder 4
(cd release-2 && env -u NO_COLOR -u CI -u FORCE_COLOR TERM=xterm script -qec "bunx okm migrate apply --lock-wait 1s" /dev/null \
  | tr -d '\r' | sed 's/\x1b\[[0-9;]*m//g' | grep -v -e '^config: ' -e '^error: "okm" exited')
wait

echo "## --lock-wait 0 tries once"
okm_holder 3
okm 2 migrate apply --lock-wait 0; echo "exit $?"
wait

echo "## readers while apply retries: holder for 2.5 s, --lock-timeout 400ms --lock-wait 10s"
okm_holder 2.5
t0=$(date +%s.%N)
okm 2 migrate apply --lock-timeout 400ms --lock-wait 10s & apply=$!
sleep 0.5
for i in 1 2 3; do PGAPPNAME=api timed "api read $i" api "select count(*) from orders" & sleep 0.3; done
wait $apply; echo "exit $?"
wait
okm 2 migrate status

echo "### release 3: a rewrite on a table of over 100,000 rows"
psql "$DATABASE_URL" -Xqc "insert into orders (customer, qty) select 'ali', 1 from generate_series(1, 149000); analyze orders"
okm 3 migrate plan
okm 3 migrate apply; echo "exit $?"
out=$(okm 3 migrate apply --json); rc=$?; echo "$out"; echo "exit $rc"
echo "## --statement-timeout covers the rewrite once the lock is held, and is not retried"
okm 3 migrate apply --allow-blocking --statement-timeout 50ms; echo "exit $?"
sql "select pg_relation_filenode('orders') as filenode_before"
t0=$(date +%s.%N)
okm 3 migrate apply --allow-blocking; echo "exit $?"
say "apply --allow-blocking returned"
sql "select pg_relation_filenode('orders') as filenode_after, format_type(atttypid, atttypmod) as qty_type from pg_attribute where attrelid = 'orders'::regclass and attname = 'qty'"
