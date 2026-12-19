# Helpers for the lock scripts. Sourced, not run.
t0=$(date +%s.%N)
now() { awk -v s="$t0" -v e="$(date +%s.%N)" 'BEGIN { printf "%5.2fs", e - s }'; }
say() { echo "[$(now)] $*"; }
# run <app-name> <sql...>: one psql session, quiet, errors on stdout
run() { local app=$1; shift; PGAPPNAME=$app psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=0 "$@" 2>&1; }
# timed <label> <app-name> <sql>: run one statement and report how long it took
timed() {
  local label=$1 app=$2 sql=$3 s e out
  s=$(date +%s.%N)
  out=$(run "$app" -Atc "$sql")
  e=$(date +%s.%N)
  say "$label finished after $(awk -v s="$s" -v e="$e" 'BEGIN { printf "%.2f", e - s }')s: $out"
}
setup() {
  run setup <<'SQL'
drop table if exists orders;
create table orders (
  id bigint generated always as identity primary key,
  customer text not null,
  total numeric(10, 2) not null
);
insert into orders (customer, total) select 'ali', 10 from generate_series(1, 1000);
SQL
}
# holder <seconds>: a session that reads orders, then stays idle in a transaction
holder() {
  run report <<SQL &
begin;
select count(*) as report_rows from orders;
\! sleep $1
commit;
SQL
}
snapshot() {
  run monitor <<'SQL'
select pid, application_name as app, state, wait_event_type as wait_type,
       pg_blocking_pids(pid) as blocked_by,
       round(extract(epoch from now() - query_start)::numeric, 1) as query_age_s,
       left(query, 45) as query
from pg_stat_activity
where datname = current_database() and application_name in ('report', 'migration', 'api')
order by query_start;
select a.application_name as app, l.mode, l.granted
from pg_locks l join pg_stat_activity a on a.pid = l.pid
where l.relation = 'orders'::regclass
order by l.granted desc, a.query_start;
SQL
}
