-- The problem, and the one-statement fix: a constant default.
create table orders (
  id bigint generated always as identity primary key,
  customer text not null
);
insert into orders (customer) select 'ali' from generate_series(1, 1000000);
analyze orders;
select pg_relation_filenode('orders') as filenode_before;

alter table orders add column region text not null;

\timing on
alter table orders add column region text not null default 'unknown';
\timing off
select pg_relation_filenode('orders') as filenode_after;
select attname, atthasmissing, attmissingval
from pg_attribute where attrelid = 'orders'::regclass and attname = 'region';

-- keep the value for existing rows, but make new writers supply one
alter table orders alter column region drop default;
insert into orders (customer) values ('bob');
insert into orders (customer, region) values ('bob', 'eu');
select region, count(*) from orders group by region order by region;

-- now() is stable, so it is evaluated once and stored like a constant
alter table orders add column created_at timestamptz not null default now();
select pg_relation_filenode('orders') as filenode_after_now,
       count(distinct created_at) as distinct_created_at from orders;
