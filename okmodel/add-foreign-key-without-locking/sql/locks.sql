-- Which locks each form takes (inside a transaction that is rolled back).
begin;
alter table orders add constraint orders_customer_fk foreign key (customer_id) references customers (id) not valid;
select relation::regclass as table_name, string_agg(mode, ', ' order by mode) as modes
  from pg_locks where pid = pg_backend_pid() and locktype = 'relation'
   and relation in ('orders'::regclass, 'customers'::regclass) group by 1 order by 1;
rollback;
