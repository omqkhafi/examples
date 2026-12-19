-- The same data as a join table, for comparison.
create table post_tags (post_id bigint not null references posts (id), tag text not null, primary key (tag, post_id));
insert into post_tags select id, unnest(tags) from posts;
analyze post_tags;
explain (analyze, buffers, costs off, timing off)
select distinct p.id, p.title from posts p join post_tags pt on pt.post_id = p.id where pt.tag in ('tournament','transfer');
select count(*) as tag_rows, pg_size_pretty(pg_total_relation_size('post_tags')) as size from post_tags;
-- Counting posts per tag is a GROUP BY on the join table, an unnest on the array.
select tag, count(*) from post_tags where tag in ('tournament','transfer') group by tag order by tag;
select tag, count(*) from posts, unnest(tags) tag where tags && array['tournament','transfer'] and tag in ('tournament','transfer') group by tag order by tag;
