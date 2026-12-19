-- What each session holds or waits for (relation locks on orders, row locks, transaction ids).
select a.application_name as app, l.locktype, l.mode, l.granted,
       coalesce(l.relation::regclass::text, '') as relation,
       coalesce(l.page || ',' || l.tuple, '') as tuple,
       coalesce(l.transactionid::text, '') as xid
from pg_locks l join pg_stat_activity a using (pid)
where a.datname = current_database() and a.application_name in ('worker', 'api', 'report')
  and (l.locktype in ('transactionid', 'tuple') or l.relation = 'orders'::regclass)
order by a.application_name, l.locktype, l.granted desc;
