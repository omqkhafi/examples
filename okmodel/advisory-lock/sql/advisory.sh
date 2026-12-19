#!/usr/bin/env bash
# Session-level and transaction-level advisory locks, and what releases them.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
KEY="hashtextextended('nightly-report', 0)"
try() { q "$1" -At -c "select '$1 try: ' || pg_try_advisory_lock($KEY)"; }
echo "## session lock: held after the statement, until unlock or disconnect"
# run1 takes the lock, then sits idle (no transaction) for 3 s.
q run1 -At -c "select 'run1 try: ' || pg_try_advisory_lock($KEY)" -c '\! sleep 3' &
sleep 0.5
try run2
q show -c "select a.application_name as app, l.locktype, l.mode, l.granted, a.state
           from pg_locks l join pg_stat_activity a using (pid) where l.locktype = 'advisory'"
say "run1's session is terminated (the process died)"
q show -At -c "select 'terminated: ' || pg_terminate_backend(pid) from pg_stat_activity where application_name = 'run1'"
sleep 0.3
try run2
echo "## transaction lock: released at commit"
q run1 -At <<SQL
begin;
select 'run1 xact try: ' || pg_try_advisory_xact_lock($KEY);
select 'run1 sees locks held: ' || count(*) from pg_locks where locktype = 'advisory' and pid = pg_backend_pid();
commit;
select 'run1 after commit, locks held: ' || count(*) from pg_locks where locktype = 'advisory' and pid = pg_backend_pid();
SQL
echo "## session lock: NOT released at commit"
q run1 -At <<SQL
begin;
select 'run1 try: ' || pg_try_advisory_lock($KEY);
commit;
select 'run1 after commit, locks held: ' || count(*) from pg_locks where locktype = 'advisory' and pid = pg_backend_pid();
select 'run1 takes it again (reentrant): ' || pg_try_advisory_lock($KEY);
select 'locks held now: ' || count(*) || ', objid ' || min(objid) from pg_locks where locktype = 'advisory' and pid = pg_backend_pid();
select 'unlock: ' || pg_advisory_unlock($KEY);
select 'unlock: ' || pg_advisory_unlock($KEY);
select 'unlock: ' || pg_advisory_unlock($KEY);
SQL
