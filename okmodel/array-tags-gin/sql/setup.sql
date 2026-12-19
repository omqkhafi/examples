-- 1,000,000 posts, each with 1 to 3 tags from a list of 40; 'tournament' and 'transfer' are rare.
create table posts (
  id bigint generated always as identity primary key,
  title text not null,
  tags text[] not null default '{}'
);
insert into posts (title, tags)
select 'post ' || g,
       case when g % 5000 = 0 then array['football', 'tournament']
            when g % 7000 = 0 then array['transfer']
            else array(select distinct 'tag' || ((g * k) % 37) from generate_series(1, 1 + g % 3) k) end
from generate_series(1, 1000000) g;
analyze posts;
