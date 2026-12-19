-- Every session in this database that is waiting or holding a transaction open, and who blocks it.
select pid, application_name as app, state,
       wait_event_type || ':' || wait_event as waiting_on,
       pg_blocking_pids(pid) as blocked_by,
       round(extract(epoch from clock_timestamp() - xact_start)::numeric, 1) as xact_s,
       left(query, 40) as query
from pg_stat_activity
where datname = current_database() and pid <> pg_backend_pid() and backend_type = 'client backend'
  and (state <> 'idle' or cardinality(pg_blocking_pids(pid)) > 0)
order by xact_start;
