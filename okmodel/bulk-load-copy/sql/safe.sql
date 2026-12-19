-- 1. COPY is all or nothing: one bad line, nothing loaded, and the error names the line.
\copy events (email, kind, amount_cents) from 'data/events-bad.csv' with (format csv)
select count(*) from events;

-- 2. PostgreSQL 17: on_error ignore skips rows whose values can't be converted...
\copy events (email, kind, amount_cents) from 'data/events-bad.csv' with (format csv, on_error ignore, log_verbosity verbose)
-- ...but not a row that breaks a constraint. The check still stops everything.
select count(*) from events;

-- 3. A staging table: load everything as text, look at it, then move the good rows in one statement.
create unlogged table events_staging (email text, kind text, amount_cents text);
\copy events_staging from 'data/events-bad.csv' with (format csv)
select *, case when amount_cents !~ '^\d+$' then 'amount is not whole cents'
               when kind not in ('purchase', 'refund') then 'unknown kind' end as problem
  from events_staging
 where amount_cents !~ '^\d+$' or kind not in ('purchase', 'refund');
insert into events (email, kind, amount_cents)
select email, kind, amount_cents::int from events_staging
 where amount_cents ~ '^\d+$' and kind in ('purchase', 'refund');
select email, kind, amount_cents from events order by id;
drop table events_staging;
truncate events;

-- 4. A generated column can't be in the COPY column list.
create table carts (id bigint generated always as identity primary key, qty int not null, unit_cents int not null,
                    total_cents int generated always as (qty * unit_cents) stored);
copy carts (qty, unit_cents, total_cents) from stdin with (format csv);
2,500,1000
\.
copy carts (qty, unit_cents) from stdin with (format csv);
2,500
\.
select * from carts;
drop table carts;

-- 5. Indexes: load a million rows with the index in place, then without it and build it after.
\timing on
\copy events (email, kind, amount_cents) from 'data/events-1m.csv' with (format csv)
\timing off
truncate events;
drop index events_email_idx;
\timing on
\copy events (email, kind, amount_cents) from 'data/events-1m.csv' with (format csv)
create index events_email_idx on events (email);
\timing off
select count(*) from events;
