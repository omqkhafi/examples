select prefs::text as p from accounts where id = 1 \gset
select pg_sleep(0.5) \g /dev/null
update accounts set prefs = jsonb_set(:'p'::jsonb, '{theme}', '"dark"') where id = 1;
