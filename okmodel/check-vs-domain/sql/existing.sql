\set VERBOSITY default
-- Adding a check to a table that already holds bad rows.
alter table customers add constraint customers_discount_range check (discount_pct between 0 and 100);
alter table customers add constraint customers_discount_range check (discount_pct between 0 and 100) not valid;
insert into customers (email, country, discount_pct) values ('new@example.com', 'SA', 120);
alter table customers validate constraint customers_discount_range;
update customers set discount_pct = 100 where discount_pct > 100;
alter table customers validate constraint customers_discount_range;
