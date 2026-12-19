-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."posts" (
  "id" bigint generated always as identity not null,
  "tags" text[] not null default '{}',
  "title" text not null,
  constraint "posts_pkey" primary key ("id")
);

-- class: expand
-- kind: create-index
-- action: ddl
-- lock: SHARE
create index "posts_tags_idx" on "public"."posts" using gin ("tags");
