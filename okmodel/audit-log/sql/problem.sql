-- The app writes its own history row next to each change it makes.
create table customers (
  id bigint generated always as identity primary key,
  email text not null unique,
  plan text not null,
  updated_at timestamptz not null default now()
);
create table customer_history (
  id bigint generated always as identity primary key,
  customer_id bigint not null,
  note text not null,
  at timestamptz not null default now()
);
insert into customers (email, plan) values ('ali@example.com', 'pro');
-- the app's "change plan" endpoint
begin;
update customers set plan = 'team', updated_at = now() where email = 'ali@example.com';
insert into customer_history (customer_id, note) values (1, 'plan pro -> team');
commit;
-- a support engineer fixes something from psql; a migration backfills a column
update customers set plan = 'free' where email = 'ali@example.com';
select id, email, plan from customers;
select customer_id, note from customer_history order by id;
