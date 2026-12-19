-- class: contract
-- name: add-region

-- class: expand
-- kind: add-column
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" add column "region" text;

-- class: contract
-- kind: backfill-contract
-- action: backfill
-- lock: ROW EXCLUSIVE
-- backfill table="public"."orders" key="id" batch=1000
-- transactional: false
update "public"."orders" set "region" = 'unknown' where "region" is null and ($1::text is null or "id" > $1::bigint) and ($2::text is null or "id" <= $2::bigint);

-- class: expand
-- kind: add-constraint
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" add constraint "orders_region_notnull" check ("region" is not null) not valid;

-- class: contract
-- kind: backfill-contract
-- action: backfill
-- lock: ROW EXCLUSIVE
-- backfill table="public"."orders" key="id" batch=1000
-- transactional: false
update "public"."orders" set "region" = 'unknown' where "region" is null and ($1::text is null or "id" > $1::bigint) and ($2::text is null or "id" <= $2::bigint);

-- class: expand
-- kind: validate-constraint
-- action: ddl
-- lock: SHARE UPDATE EXCLUSIVE
-- transactional: false
alter table "public"."orders" validate constraint "orders_region_notnull";

-- class: contract
-- kind: set-not-null
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" alter column "region" set not null;

-- class: expand
-- kind: drop-not-null-check
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."orders" drop constraint "orders_region_notnull";
