\set VERBOSITY default
-- The app validates every form. A one-off import does not go through the app.
create table customers (
  id bigint generated always as identity primary key,
  email text not null,
  country text not null,
  discount_pct numeric(5,2) not null default 0
);
copy customers (email, country, discount_pct) from stdin with (format csv);
ali@example.com,SA,10
"",SA,0
sara@example,usa,150
\.
select id, email, country, discount_pct from customers order by id;
