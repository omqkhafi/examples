-- Which type changes rewrite the table? Compare the table's relfilenode before and after each ALTER.
-- A new relfilenode means Postgres wrote a new copy of the table.
\timing on
create temp table fn (step text, before oid, after oid, idx_before oid, idx_after oid);

insert into fn select 'note varchar(50) -> varchar(200)', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
alter table orders alter column note type varchar(200);
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'note varchar(200) -> varchar(300) using note::varchar(300)', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
alter table orders alter column note type varchar(300) using note::varchar(300);
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'note varchar(300) -> text', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
alter table orders alter column note type text;
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'placed_at timestamp -> timestamptz (TimeZone=UTC)', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
set timezone = 'UTC';
alter table orders alter column placed_at type timestamptz;
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'placed_at timestamptz -> timestamp (TimeZone=Asia/Riyadh)', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
set timezone = 'Asia/Riyadh';
alter table orders alter column placed_at type timestamp;
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'total_cents integer -> bigint', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
alter table orders alter column total_cents type bigint;
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;

insert into fn select 'note text -> varchar(20)', pg_relation_filenode('orders'), null, pg_relation_filenode('orders_placed_at_idx'), null;
alter table orders alter column note type varchar(20);
update fn set after = pg_relation_filenode('orders'), idx_after = pg_relation_filenode('orders_placed_at_idx') where after is null;
\timing off
select step,
       case when before = after then 'no rewrite' else 'REWRITE' end as "table",
       case when idx_before = idx_after then 'kept' else 'REBUILT' end as placed_at_index
from fn;
