-- jsonb_set on a NULL document
create temp table c (id int primary key, prefs jsonb, tags text[]);
insert into c values (1, null, null);
update c set prefs = jsonb_set(prefs, '{theme}', '"dark"') where id = 1;
select prefs is null as prefs_still_null from c;
update c set prefs = jsonb_set(coalesce(prefs, '{}'), '{theme}', '"dark"') where id = 1;
select prefs from c;
-- a path whose parent key is missing
update c set prefs = jsonb_set(prefs, '{notify,email}', 'true') where id = 1;
select prefs from c;
-- || is a shallow merge: a nested object is replaced, not merged
update c set prefs = '{"notify": {"email": true, "sms": true}}' where id = 1;
update c set prefs = prefs || '{"notify": {"email": false}}' where id = 1;
select prefs from c;
-- append to a JSON array inside the document
update c set prefs = jsonb_set(prefs, '{recent}', coalesce(prefs -> 'recent', '[]') || '"invoices"') where id = 1;
update c set prefs = jsonb_set(prefs, '{recent}', coalesce(prefs -> 'recent', '[]') || '"reports"') where id = 1;
select prefs -> 'recent' as recent from c;
-- merge several top-level keys
update c set prefs = prefs || '{"theme": "dark", "lang": "ar"}' where id = 1;
select prefs from c;
-- remove a key
update c set prefs = prefs - 'recent' where id = 1;
select prefs from c;
-- array_append on a NULL array starts a new array; jsonb || on NULL stays NULL
update c set tags = array_append(tags, 'vip') where id = 1;
select tags from c;
update c set tags = array_remove(array_append(tags, 'beta'), 'vip') where id = 1;
select tags from c;
select (null::jsonb || '{"a": 1}') is null as jsonb_concat_null_is_null;
