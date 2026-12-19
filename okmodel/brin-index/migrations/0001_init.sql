-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."events_log" (
  "createdAt" timestamptz not null,
  "deviceId" integer not null,
  "id" bigint generated always as identity not null,
  "reading" numeric not null,
  constraint "events_log_pkey" primary key ("id")
);

-- class: expand
-- kind: create-index
-- action: ddl
-- lock: SHARE
create index "events_log_createdAt_idx" on "public"."events_log" using brin ("createdAt") with (pages_per_range=32);
