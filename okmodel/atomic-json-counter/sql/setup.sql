drop table if exists accounts;
create table accounts (
  id bigint primary key,
  name text not null,
  credits integer not null,
  prefs jsonb,
  tags text[] not null default '{}'
);
insert into accounts values (1, 'Ali', 10, '{"theme": "light", "lang": "en"}', '{early}');
