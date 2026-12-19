-- class: expand
-- name: init

-- class: expand
-- kind: create-domain
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create domain "public"."email_address" as text constraint "email_address_check" check (VALUE ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$');

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."customers" (
  "country" text not null,
  "discount_pct" numeric(5,2) not null default 0,
  "email" email_address not null,
  "id" bigint generated always as identity not null,
  constraint "customers_pkey" primary key ("id")
);

-- class: expand
-- kind: add-constraint
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."customers" add constraint "customers_country_code_check" check (country ~ '^[A-Z]{2}$');

-- class: expand
-- kind: add-constraint
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."customers" add constraint "customers_discount_range_check" check (discount_pct between 0 and 100);

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."invoices" (
  "billing_email" email_address,
  "id" bigint generated always as identity not null,
  constraint "invoices_pkey" primary key ("id")
);
