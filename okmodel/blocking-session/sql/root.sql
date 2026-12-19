-- The root blockers: sessions that block someone and wait for no one.
select pid, application_name as app, state,
       round(extract(epoch from clock_timestamp() - state_change)::numeric, 1) as in_state_s,
       (select count(*) from pg_stat_activity w where a.pid = any (pg_blocking_pids(w.pid))) as blocks
from pg_stat_activity a
where cardinality(pg_blocking_pids(pid)) = 0
  and exists (select 1 from pg_stat_activity w where a.pid = any (pg_blocking_pids(w.pid)));
