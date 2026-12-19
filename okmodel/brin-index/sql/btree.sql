create index events_log_created_btree on events_log (created_at);
select pg_size_pretty(pg_relation_size('events_log_created_btree')) as btree_size;
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_log where created_at >= '2026-06-01 00:00+00' and created_at < '2026-06-02 00:00+00';
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_log where created_at >= '2026-06-01 00:00+00' and created_at < '2026-07-01 00:00+00';
drop index events_log_created_btree;
