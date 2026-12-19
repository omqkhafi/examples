-- The same 1,000,000 posts as sql/setup.sql, for the OKModel table.
insert into posts (title, tags)
select 'post ' || g,
       case when g % 5000 = 0 then array['football', 'tournament']
            when g % 7000 = 0 then array['transfer']
            else array(select distinct 'tag' || ((g * k) % 37) from generate_series(1, 1 + g % 3) k) end
from generate_series(1, 1000000) g;
analyze posts;
