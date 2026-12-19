create index events_log_created_brin on events_log using brin (created_at);
select pg_size_pretty(pg_relation_size('events_log_created_brin')) as brin_size;
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_log where created_at >= '2026-06-01 00:00+00' and created_at < '2026-06-02 00:00+00';
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_log where created_at >= '2026-06-01 00:00+00' and created_at < '2026-07-01 00:00+00';
-- Smaller ranges: a bigger index, fewer wasted rows.
create index events_log_created_brin16 on events_log using brin (created_at) with (pages_per_range = 16);
select pg_size_pretty(pg_relation_size('events_log_created_brin16')) as brin16_size;
drop index events_log_created_brin;
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_log where created_at >= '2026-06-01 00:00+00' and created_at < '2026-06-02 00:00+00';
drop index events_log_created_brin16;
