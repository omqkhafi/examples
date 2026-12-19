-- 2 million orders with a 4-byte integer id that is running out of room.
create sequence orders_id_seq as integer;
create table orders (
  id integer primary key default nextval('orders_id_seq'),
  customer text not null,
  note varchar(50),
  total_cents integer not null,
  placed_at timestamp not null
);
alter sequence orders_id_seq owned by orders.id;
create index orders_placed_at_idx on orders (placed_at);
insert into orders (customer, note, total_cents, placed_at)
select 'customer ' || g, 'note ' || g, (g % 50000), timestamp '2026-01-01' + g * interval '1 second'
from generate_series(1, 2000000) g;
analyze orders;
select pg_size_pretty(pg_total_relation_size('orders')) as orders_size;
