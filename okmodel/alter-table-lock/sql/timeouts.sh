#!/usr/bin/env bash
# statement_timeout vs lock_timeout, and idle_in_transaction_session_timeout.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
setup
echo "## lock_timeout covers the wait for a lock, not the work"
timed "lock_timeout 1s, 2 s of work" migration "set lock_timeout = '1s'; select pg_sleep(2), 'done'"
echo "## statement_timeout covers the whole statement"
timed "statement_timeout 1s, 2 s of work" migration "set statement_timeout = '1s'; select pg_sleep(2), 'done'"
echo "## statement_timeout also stops the wait"
holder 3
sleep 0.3
timed "statement_timeout 1s, waiting for a lock" migration "set statement_timeout = '1s'; alter table orders add column note text"
wait
echo "## idle_in_transaction_session_timeout ends the holder"
run report <<'SQL' &
set idle_in_transaction_session_timeout = '1s';
begin;
select count(*) as report_rows from orders;
\! sleep 3
select 'still here' as report;
commit;
SQL
sleep 0.3
timed "migration (no lock_timeout)" migration "alter table orders add column note2 text"
wait
say "report session output above: it was ended by the server" 
