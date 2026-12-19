-- Step 1: add it NOT VALID. Existing rows are not checked; new writes are.
set lock_timeout = '2s';
\timing on
alter table orders add constraint orders_customer_fk foreign key (customer_id) references customers (id) not valid;
\timing off
select conname, convalidated from pg_constraint where conname = 'orders_customer_fk';
insert into orders (customer_id, total) values (900003, 5.00);
update orders set customer_id = 900004 where id = 1;
delete from customers where id = 7;

-- Step 2: VALIDATE finds the old orphans and stops at the first one.
\timing on
alter table orders validate constraint orders_customer_fk;
\timing off

-- Find all of them.
select o.customer_id, count(*) as orders
  from orders o
 where not exists (select 1 from customers c where c.id = o.customer_id)
 group by o.customer_id order by 1;
