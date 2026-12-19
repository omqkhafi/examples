-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."ledger" (
  "amount" bigint not null,
  "id" bigint generated always as identity not null,
  constraint "ledger_pkey" primary key ("id")
);

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."orders" (
  "cents" bigint not null,
  "customer" text not null,
  "id" bigint generated always as identity not null,
  constraint "orders_pkey" primary key ("id")
);
