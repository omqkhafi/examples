-- The same index on the same rows, stored in random order.
create index events_shuffled_created_brin on events_shuffled using brin (created_at);
explain (analyze, buffers, costs off) select count(*), avg(reading) from events_shuffled where created_at >= '2026-06-01 00:00+00' and created_at < '2026-06-02 00:00+00';
