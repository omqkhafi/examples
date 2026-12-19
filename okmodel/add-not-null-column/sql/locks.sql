-- Which lock each step takes, read from pg_locks inside the step's transaction.
create table orders3 (id bigint generated always as identity primary key, region text);
insert into orders3 (region) values ('me');
create view my_locks as
  select mode from pg_locks
  where relation = 'orders3'::regclass and pid = pg_backend_pid() order by mode;
begin;
alter table orders3 add constraint orders3_region_not_null check (region is not null) not valid;
select 'add check not valid' as step, * from my_locks;
commit;
begin;
alter table orders3 validate constraint orders3_region_not_null;
select 'validate' as step, * from my_locks;
commit;
begin;
alter table orders3 alter column region set not null;
select 'set not null' as step, * from my_locks;
commit;
