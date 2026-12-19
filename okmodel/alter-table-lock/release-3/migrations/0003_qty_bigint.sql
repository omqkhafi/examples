-- class: contract
-- name: qty_bigint

-- class: contract
-- kind: set-column-type
-- action: ddl
-- lock: ACCESS EXCLUSIVE
-- weight: rewrite
-- okm-allow OKM1524: planned 30 s maintenance window
alter table "public"."orders" alter column "qty" set data type bigint using "qty"::bigint;
