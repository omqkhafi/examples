-- Before: no index.
explain (analyze, buffers, costs off, timing off)
select id, title from posts where tags && array['tournament','transfer'];
create index posts_tags_gin on posts using gin (tags);
analyze posts;
-- After: the GIN index.
explain (analyze, buffers, costs off, timing off)
select id, title from posts where tags && array['tournament','transfer'];
explain (analyze, buffers, costs off, timing off)
select id, title from posts where tags @> array['football','tournament'];
-- = ANY(tags) means the same as && with one element, but GIN cannot serve it.
explain (analyze, buffers, costs off, timing off)
select id from posts where 'tournament' = any(tags);
explain (analyze, buffers, costs off, timing off)
select id from posts where tags && array['tournament'];
select pg_size_pretty(pg_relation_size('posts_tags_gin')) as gin_size, pg_size_pretty(pg_table_size('posts')) as table_size;
