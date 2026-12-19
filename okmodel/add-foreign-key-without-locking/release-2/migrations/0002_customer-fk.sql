-- class: expand
-- name: customer-fk

-- class: expand
-- kind: add-constraint
-- action: ddl
-- lock: SHARE ROW EXCLUSIVE; SHARE ROW EXCLUSIVE on "public"."customers"
alter table "public"."orders" add constraint "orders_customerId_fkey" foreign key ("customerId") references "public"."customers" ("id") not valid;

-- class: expand
-- kind: validate-constraint
-- action: ddl
-- lock: SHARE UPDATE EXCLUSIVE; ROW SHARE on "public"."customers"
-- transactional: false
-- okm-allow OKM1532: orphan orders are repaired before this release
alter table "public"."orders" validate constraint "orders_customerId_fkey";
