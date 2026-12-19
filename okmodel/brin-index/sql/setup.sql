-- An append-only log: 2,000,000 rows, one every 15 seconds for about a year, inserted in time order.
create table events_log (
  id bigint generated always as identity primary key,
  created_at timestamptz not null,
  device_id integer not null,
  reading numeric not null
);
insert into events_log (created_at, device_id, reading)
select timestamptz '2026-01-01 00:00+00' + g * interval '15 seconds', g % 500, (g % 1000) / 10.0
from generate_series(1, 2000000) g;
-- The same rows in random physical order, as after a bulk load that wasn't sorted.
create table events_shuffled (like events_log including all);
insert into events_shuffled overriding system value select * from events_log order by random();
vacuum analyze events_log, events_shuffled;
select tablename, attname, round(correlation::numeric, 3) as correlation from pg_stats where tablename in ('events_log', 'events_shuffled') and attname = 'created_at' order by 1;
select pg_size_pretty(pg_table_size('events_log')) as table_size;
