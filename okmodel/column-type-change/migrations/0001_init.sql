-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."orders" (
  "customer" text not null,
  "id" bigint generated always as identity not null,
  "note" varchar(50),
  "totalCents" integer not null,
  constraint "orders_pkey" primary key ("id")
);
