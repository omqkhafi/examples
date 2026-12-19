update accounts
   set credits = credits + 1,
       prefs   = jsonb_set(prefs, '{lang}', '"ar"'),
       tags    = array_append(tags, 'beta')
 where id = 1
returning credits;
