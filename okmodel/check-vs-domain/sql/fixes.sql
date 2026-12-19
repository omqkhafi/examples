\set VERBOSITY default
-- Fix A: CHECK constraints on the table.
create table customers_checked (
  id bigint generated always as identity primary key,
  email text not null check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  country text not null check (country ~ '^[A-Z]{2}$'),
  discount_pct numeric(5,2) not null default 0 check (discount_pct between 0 and 100)
);
copy customers_checked (email, country, discount_pct) from stdin with (format csv);
ali@example.com,SA,10
sara@example,usa,150
\.
insert into customers_checked (email, country, discount_pct) values ('sara@example.com', 'SA', 150);
select count(*) from customers_checked;

-- A rule across two columns is a table check.
create table promotions (
  id bigint generated always as identity primary key,
  starts_on date not null,
  ends_on date not null,
  constraint promotions_dates check (ends_on > starts_on)
);
insert into promotions (starts_on, ends_on) values ('2026-12-10', '2026-12-01');

-- A check cannot look at other rows or tables.
create table orders_bad (customer_id bigint check (exists (select 1 from customers_checked c where c.id = customer_id)));

-- Fix B: a domain, when the same rule belongs on many columns.
create domain email_address as text check (value ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$');
create table suppliers (id bigint generated always as identity primary key, contact_email email_address not null);
create table invoices (id bigint generated always as identity primary key, billing_email email_address, cc_email email_address);
insert into suppliers (contact_email) values ('ops@supplier.example');
insert into invoices (billing_email) values ('ali@example');
copy invoices (billing_email, cc_email) from stdin with (format csv);
ali@example.com,sara@example
\.

-- NULL passes a domain check unless the column (or domain) says NOT NULL.
insert into invoices (billing_email, cc_email) values (null, null);
select count(*) as invoices, count(billing_email) as with_email from invoices;

-- Tightening a domain checks every column that uses it.
insert into invoices (billing_email) values ('Ali@Example.com');
alter domain email_address add constraint email_address_lower check (value = lower(value));
alter domain email_address add constraint email_address_lower check (value = lower(value)) not valid;
insert into invoices (billing_email) values ('Sara@Example.com');
alter domain email_address validate constraint email_address_lower;
update invoices set billing_email = lower(billing_email) where billing_email <> lower(billing_email);
alter domain email_address validate constraint email_address_lower;

-- Both kinds of violation are SQLSTATE 23514.
\set VERBOSITY verbose
insert into suppliers (contact_email) values ('nope');
insert into customers_checked (email, country) values ('nope', 'SA');
\set VERBOSITY default

-- Where to see them.
select conname, contypid::regtype as domain, pg_get_constraintdef(oid) from pg_constraint where contypid = 'email_address'::regtype order by conname;
select table_name, column_name from information_schema.columns where domain_name = 'email_address' order by 1, 2;
