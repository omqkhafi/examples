-- Step 3: build the new unique index without blocking writes, and prove NOT NULL with a NOT VALID check.
\timing on
create unique index concurrently orders_id_new_key on orders (id_new);
alter table orders add constraint orders_id_new_not_null check (id_new is not null) not valid;
alter table orders validate constraint orders_id_new_not_null;
\timing off
-- Step 4: the swap. One short transaction; every statement here only touches the catalog.
\timing on
begin;
set local lock_timeout = '2s';
lock table orders in access exclusive mode;
alter table orders alter column id_new set not null;
alter table orders drop constraint orders_id_new_not_null;
alter table orders drop constraint orders_pkey;
alter table orders add constraint orders_pkey primary key using index orders_id_new_key;
alter sequence orders_id_seq as bigint;
alter table orders alter column id_new set default nextval('orders_id_seq');
alter sequence orders_id_seq owned by orders.id_new;
drop trigger orders_id_sync on orders;
drop function orders_id_sync();
alter table orders drop column id;
alter table orders rename column id_new to id;
commit;
\timing off
\d orders
select seqtypid::regtype as seq_type, seqmax from pg_sequence where seqrelid = 'orders_id_seq'::regclass;
insert into orders (customer, total_cents, placed_at) values ('Ali', 1999, now()) returning id;
select count(*) as rows, max(id) from orders;
