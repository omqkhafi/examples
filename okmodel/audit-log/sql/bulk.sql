-- 20,000 rows, one UPDATE that changes every row: no trigger, row trigger, statement trigger.
create table bulk_customers (
  id bigint generated always as identity primary key,
  email text not null,
  plan text not null,
  updated_at timestamptz not null default now()
);
insert into bulk_customers (email, plan)
select 'user' || g || '@example.com', 'pro' from generate_series(1, 20000) g;
vacuum analyze bulk_customers;

explain (analyze, buffers, costs off, summary off)
update bulk_customers set plan = 'team';

create trigger bulk_audit_row after update on bulk_customers
  for each row execute function audit_row();
explain (analyze, buffers, costs off, summary off)
update bulk_customers set plan = 'free';
drop trigger bulk_audit_row on bulk_customers;

-- Statement-level version: one call per statement, reading transition tables.
create function audit_update_stmt() returns trigger language plpgsql as $$
begin
  insert into audit_log (table_name, op, row_id, old_values, new_values)
  select tg_table_name, 'update', nr.id::text, d.o, d.n
    from new_rows nr
    join old_rows orw on orw.id = nr.id
    cross join lateral (select to_jsonb(orw) - 'updated_at' as oj, to_jsonb(nr) - 'updated_at' as nj) j
    cross join lateral (
      select jsonb_object_agg(e.key, j.oj -> e.key) as o, jsonb_object_agg(e.key, e.value) as n
        from jsonb_each(j.nj) e
       where e.value is distinct from j.oj -> e.key
    ) d
   where d.n is not null;
  return null;
end $$;
create trigger bulk_audit_stmt after update on bulk_customers
  referencing old table as old_rows new table as new_rows
  for each statement execute function audit_update_stmt();
explain (analyze, buffers, costs off, summary off)
update bulk_customers set plan = 'pro';

select op, count(*) from audit_log where table_name = 'bulk_customers' group by op;

-- Reading one row's history: with and without the (table_name, row_id, id) index.
vacuum analyze audit_log;
explain (analyze, buffers, costs off, summary off)
select * from audit_log where table_name = 'bulk_customers' and row_id = '777' order by id;
drop index audit_log_row_idx;
explain (analyze, buffers, costs off, summary off)
select * from audit_log where table_name = 'bulk_customers' and row_id = '777' order by id;
create index audit_log_row_idx on audit_log (table_name, row_id, id);
