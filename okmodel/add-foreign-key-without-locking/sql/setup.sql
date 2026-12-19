-- 200,000 customers and 20 million orders. Three old orders point at a customer that was deleted long ago.
create table customers (id bigint primary key, name text not null);
insert into customers select g, 'Customer ' || g from generate_series(1, 200000) g;
create table orders (
  id bigint generated always as identity primary key,
  customer_id bigint not null,
  total numeric(10,2) not null
);
insert into orders (customer_id, total)
  select 1 + (g % 200000), (g % 500) + 0.99 from generate_series(1, 20000000) g;
insert into orders (customer_id, total) values (900001, 10.00), (900001, 12.50), (900002, 7.25);
create index orders_customer_id_idx on orders (customer_id);
vacuum analyze customers, orders;
select pg_size_pretty(pg_total_relation_size('orders')) as orders_size;
