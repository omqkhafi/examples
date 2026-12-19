-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."customers" (
  "id" bigint generated always as identity not null,
  "name" text not null,
  constraint "customers_pkey" primary key ("id")
);

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."orders" (
  "customerId" bigint not null,
  "id" bigint generated always as identity not null,
  "totalCents" integer not null,
  constraint "orders_pkey" primary key ("id")
);

-- class: expand
-- kind: create-index
-- action: ddl
-- lock: SHARE
create index "orders_customerId_idx" on "public"."orders" ("customerId");
