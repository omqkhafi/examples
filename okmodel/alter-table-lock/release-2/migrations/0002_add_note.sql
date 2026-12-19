-- class: expand
-- name: add_note

-- class: expand
-- kind: add-column
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" add column "note" text;
