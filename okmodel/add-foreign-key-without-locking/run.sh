#!/usr/bin/env bash
# Runs the whole repro against an EMPTY database in $DATABASE_URL (needs psql and Bun; PostgreSQL 15 or later).
# Part 1 is plain Postgres in a scratch schema. Part 2 is OKModel: release 2 adds orders.customerId -> customers.
set -uo pipefail
cd "$(dirname "$0")"
okm() { local d=$1; shift; echo "\$ bunx okm $*"; (cd "$d" && bunx okm "$@" 2>&1 | grep -v -e '^config: ' -e '^error: "okm" exited'; return "${PIPESTATUS[0]}"); }
elapsed() { awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", b - a }'; }
psql "$DATABASE_URL" -XAtc "select 'server_version ' || current_setting('server_version')"
bun --version | sed 's/^/bun /'

echo "### plain Postgres (schema sqldemo)"
psql "$DATABASE_URL" -XAtqc "drop schema if exists sqldemo cascade; create schema sqldemo"
export PGOPTIONS='-c search_path=sqldemo'
echo "## sql/setup.sql"; psql "$DATABASE_URL" -X -e -f sql/setup.sql 2>&1
echo "## the one-statement foreign key, with two writers arriving 0.3 s later"
./sql/with-writers.sh "alter table orders add constraint orders_customer_fk foreign key (customer_id) references customers (id)"
echo "## sql/locks.sql"; psql "$DATABASE_URL" -X -e -f sql/locks.sql 2>&1
echo "## sql/not-valid.sql"; psql "$DATABASE_URL" -X -e -f sql/not-valid.sql 2>&1
echo "## sql/repair.sql"; psql "$DATABASE_URL" -X -e -f sql/repair.sql 2>&1
echo "## VALIDATE, with the same two writers"
./sql/with-writers.sh "alter table orders validate constraint orders_customer_fk"
echo "## sql/check.sql"; psql "$DATABASE_URL" -X -e -f sql/check.sql 2>&1
unset PGOPTIONS
psql "$DATABASE_URL" -XAtqc "drop schema sqldemo cascade"

echo "### OKModel"
rm -f release-2/migrations/0002_*
echo "## release 1: customers and orders, no foreign key; 200,000 customers, 10,000,000 orders, 2 orphans"
okm release-1 migrate apply
psql "$DATABASE_URL" -Xq -c "insert into customers (name) select 'Customer ' || g from generate_series(1, 200000) g" \
  -c "insert into orders (\"customerId\", \"totalCents\") select 1 + (g % 200000), g % 50000 from generate_series(1, 10000000) g" \
  -c "insert into orders (\"customerId\", \"totalCents\") values (900001, 1000), (900002, 725)" -c "vacuum analyze customers, orders"
mkdir -p release-2/migrations; cp release-1/migrations/0001_* release-2/migrations/
echo "## release 2: generate"
okm release-2 generate customer-fk; echo "exit $?"
okm release-2 generate customer-fk --ack OKM1532="orphan orders are repaired before this release"; echo "exit $?"
grep -v -e '^-- class' release-2/migrations/0002_customer-fk.sql
echo "## apply while the orphans are still there"
okm release-2 migrate apply; echo "exit $?"
psql "$DATABASE_URL" -X -c "select conname, convalidated from pg_constraint where conrelid = 'orders'::regclass and contype = 'f'"
echo "## repair, then apply with a writer arriving 0.6 s later"
psql "$DATABASE_URL" -X -c "insert into customers (name) values ('Deleted customer') returning id" \
  -c "update orders set \"customerId\" = (select id from customers where name = 'Deleted customer') where \"customerId\" > 200000"
(
  sleep 0.6
  psql "$DATABASE_URL" -X -c "select relation::regclass as table_name, string_agg(mode, ', ' order by mode) as modes_held_by_apply
                                from pg_locks l join pg_stat_activity a using (pid)
                               where l.locktype = 'relation' and l.granted and a.pid <> pg_backend_pid()
                                 and l.relation in ('orders'::regclass, 'customers'::regclass) group by 1 order by 1"
) &
watch=$!
(
  sleep 0.6
  t0=$(date +%s.%N); psql "$DATABASE_URL" -XAtq -c "insert into orders (\"customerId\", \"totalCents\") values (42, 1999)"; t1=$(date +%s.%N)
  echo "insert into orders waited $(elapsed "$t0" "$t1") s"
) > /tmp/f2_okw.$$ &
w=$!
t0=$(date +%s.%N)
okm release-2 migrate apply; echo "exit $?"
t1=$(date +%s.%N)
wait $watch $w
echo "apply took $(elapsed "$t0" "$t1") s"
cat /tmp/f2_okw.$$; rm -f /tmp/f2_okw.$$
psql "$DATABASE_URL" -X -c "select conname, convalidated from pg_constraint where conrelid = 'orders'::regclass and contype = 'f'"
