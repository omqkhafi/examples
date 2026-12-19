-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."orders" (
  "id" integer not null,
  "status" text not null,
  constraint "orders_pkey" primary key ("id")
);
