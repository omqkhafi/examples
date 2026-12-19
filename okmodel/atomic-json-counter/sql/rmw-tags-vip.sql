select tags::text as t from accounts where id = 1 \gset
select pg_sleep(0.5) \g /dev/null
update accounts set tags = array_append(:'t'::text[], 'vip') where id = 1;
