-- No sensible constant: add nullable, backfill, then prove NOT NULL with a validated check.
create table orders2 (
  id bigint generated always as identity primary key,
  customer text not null,
  country text not null
);
insert into orders2 (customer, country)
select 'ali', (array['SA', 'AE', 'DE'])[1 + i % 3] from generate_series(1, 1000000) as i;
analyze orders2;

alter table orders2 add column region text;

-- backfill in batches of 50,000 ids, one commit per batch
do $$
declare
  lo bigint := 0;
  hi bigint := (select max(id) from orders2);
begin
  while lo < hi loop
    update orders2
    set region = case country when 'DE' then 'eu' else 'me' end
    where id > lo and id <= lo + 50000 and region is null;
    commit;
    lo := lo + 50000;
  end loop;
end $$;

alter table orders2 add constraint orders2_region_not_null check (region is not null) not valid;
\timing on
alter table orders2 validate constraint orders2_region_not_null;
set client_min_messages = debug1;
alter table orders2 alter column region set not null;
reset client_min_messages;
\timing off
alter table orders2 drop constraint orders2_region_not_null;
select region, count(*) from orders2 group by region order by region;

-- for comparison: SET NOT NULL with no check scans the table under ACCESS EXCLUSIVE
alter table orders2 alter column region drop not null;
\timing on
alter table orders2 alter column region set not null;
\timing off
