-- class: expand
-- name: init

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."audit_log" (
  "actor" text default nullif(current_setting('app.user_id', true), ''),
  "at" timestamptz not null default now(),
  "id" bigint generated always as identity not null,
  "new_values" jsonb,
  "old_values" jsonb,
  "op" text not null,
  "row_id" text not null,
  "table_name" text not null,
  "txid" bigint not null default pg_current_xact_id()::text::bigint,
  constraint "audit_log_pkey" primary key ("id")
);

-- class: expand
-- kind: create-index
-- action: ddl
-- lock: SHARE
create index "audit_log_table_name_row_id_id_idx" on "public"."audit_log" ("table_name", "row_id", "id");

-- class: expand
-- kind: create-table
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create table "public"."customers" (
  "email" text not null,
  "id" bigint generated always as identity not null,
  "plan" text not null,
  "updated_at" timestamptz not null default now(),
  constraint "customers_pkey" primary key ("id")
);

-- class: expand
-- kind: add-constraint
-- action: ddl
-- lock: ACCESS EXCLUSIVE
alter table "public"."customers" add constraint "customers_email_key" unique ("email");

-- class: expand
-- kind: create-function
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create function "public"."audit_row"() returns trigger language plpgsql volatile security invoker as $okm$
declare
  o jsonb := case when tg_op <> 'INSERT' then to_jsonb(old) - 'updated_at' end;
  n jsonb := case when tg_op <> 'DELETE' then to_jsonb(new) - 'updated_at' end;
  rid text := coalesce(n ->> 'id', o ->> 'id');
begin
  if tg_op = 'UPDATE' then
    select jsonb_object_agg(e.key, o -> e.key), jsonb_object_agg(e.key, e.value)
      into o, n
      from jsonb_each(to_jsonb(new) - 'updated_at') as e
     where e.value is distinct from (to_jsonb(old) -> e.key);
    if n is null then
      return null;
    end if;
  end if;
  insert into audit_log (table_name, op, row_id, old_values, new_values)
  values (tg_table_name, lower(tg_op), rid, o, n);
  return null;
end$okm$;

-- class: expand
-- kind: create-trigger
-- action: ddl
-- lock: ACCESS EXCLUSIVE
create trigger "customers_audit" after insert or update or delete on "public"."customers" for each row execute function "public"."audit_row"();
