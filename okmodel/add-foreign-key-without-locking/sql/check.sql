-- The same two steps work for a CHECK constraint.
\timing on
alter table orders add constraint orders_total_positive check (total > 0) not valid;
alter table orders validate constraint orders_total_positive;
\timing off
select conname, contype, convalidated from pg_constraint where conrelid = 'orders'::regclass and contype in ('c', 'f') order by 1;
