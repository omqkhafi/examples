-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."events" (
  "amountCents" integer not null,
  "email" text not null,
  "id" bigint generated always as identity not null,
  "kind" text not null,
  constraint "events_pkey" primary key ("id")
);

-- class: expand
-- kind: create-index
-- action: ddl
-- lock: SHARE
create index "events_email_idx" on "public"."events" ("email");
