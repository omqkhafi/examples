-- Step 1 (expand): a new bigint column, and a trigger that keeps it in step with every new or changed row.
\timing on
alter table orders add column id_new bigint;
create function orders_id_sync() returns trigger language plpgsql as $$
begin
  new.id_new := new.id;
  return new;
end $$;
create trigger orders_id_sync before insert or update of id on orders
  for each row execute function orders_id_sync();
\timing off
