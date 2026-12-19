-- class: contract
-- name: widen

-- class: contract
-- kind: set-column-type
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" alter column "note" set data type varchar(200) using "note"::varchar(200);

-- class: contract
-- kind: set-column-type
-- action: ddl
-- lock: ACCESS EXCLUSIVE
-- weight: rewrite
-- okm-allow OKM1524: orders table is small; maintenance window booked
alter table "public"."orders" alter column "totalCents" set data type bigint using "totalCents"::bigint;
