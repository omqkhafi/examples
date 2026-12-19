-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."reports" (
  "day" text not null,
  "id" bigint generated always as identity not null,
  constraint "reports_pkey" primary key ("id")
);
