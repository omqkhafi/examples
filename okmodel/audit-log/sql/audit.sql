-- One audit table for every audited table.
create table audit_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  txid bigint not null default pg_current_xact_id()::text::bigint,
  actor text default nullif(current_setting('app.user_id', true), ''),
  table_name text not null,
  op text not null,
  row_id text not null,
  old_values jsonb,
  new_values jsonb
);
create index audit_log_row_idx on audit_log (table_name, row_id, id);

-- One generic AFTER ROW trigger function. INSERT keeps the new row, DELETE the old row,
-- UPDATE only the columns whose value changed. updated_at is ignored, and an UPDATE
-- that changes nothing else writes no audit row.
create function audit_row() returns trigger language plpgsql as $$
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
end $$;

create trigger customers_audit
  after insert or update or delete on customers
  for each row execute function audit_row();

-- the same three writes as before
update customers set plan = 'team', updated_at = now() where email = 'ali@example.com';
update customers set plan = 'free' where email = 'ali@example.com';
update customers set updated_at = now() where email = 'ali@example.com';  -- touch only
update customers set plan = plan where email = 'ali@example.com';         -- no real change
insert into customers (email, plan) values ('sara@example.com', 'pro');
delete from customers where email = 'sara@example.com';
select id, actor, op, row_id, old_values, new_values from audit_log order by id;

-- who: the app sets a transaction-local setting; psql leaves it unset
begin;
select set_config('app.user_id', 'ali', true);
update customers set plan = 'pro' where email = 'ali@example.com';
commit;
select current_setting('app.user_id', true) as after_commit;
update customers set plan = 'team' where email = 'ali@example.com';
select id, actor, op, old_values, new_values from audit_log where id > 3 order by id;

-- a rolled-back change leaves no audit row
begin;
update customers set plan = 'enterprise' where email = 'ali@example.com';
rollback;
select count(*) as audit_rows from audit_log;

-- history of one row
select at::date, actor, op, old_values ->> 'plan' as old_plan, new_values ->> 'plan' as new_plan
  from audit_log where table_name = 'customers' and row_id = '1' order by id;

-- row triggers do not fire on TRUNCATE
create table scratch (id bigint generated always as identity primary key, v text);
create trigger scratch_audit after insert or update or delete on scratch
  for each row execute function audit_row();
insert into scratch (v) values ('a'), ('b');
truncate scratch;
select op, count(*) from audit_log where table_name = 'scratch' group by op;
