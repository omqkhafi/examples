-- Rows added after the index was built: their ranges are not summarized until vacuum (or brin_summarize_new_values).
create index events_log_created_brin on events_log using brin (created_at);
insert into events_log (created_at, device_id, reading)
select timestamptz '2027-01-01 00:00+00' + g * interval '15 seconds', g % 500, 1 from generate_series(1, 100000) g;
explain (analyze, buffers, costs off) select count(*) from events_log where created_at >= '2027-01-05 00:00+00' and created_at < '2027-01-06 00:00+00';
select brin_summarize_new_values('events_log_created_brin') as ranges_summarized;
explain (analyze, buffers, costs off) select count(*) from events_log where created_at >= '2027-01-05 00:00+00' and created_at < '2027-01-06 00:00+00';
