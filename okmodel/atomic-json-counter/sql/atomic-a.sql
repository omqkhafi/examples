begin;
update accounts
   set credits = credits + 1,
       prefs   = jsonb_set(prefs, '{theme}', '"dark"'),
       tags    = array_append(tags, 'vip')
 where id = 1;
select pg_sleep(1) \g /dev/null
commit;
