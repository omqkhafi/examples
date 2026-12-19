-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."accounts" (
  "credits" integer not null,
  "id" bigint generated always as identity not null,
  "name" text not null,
  "prefs" jsonb,
  "tags" text[] not null,
  constraint "accounts_pkey" primary key ("id")
);
