-- && is "any of these", @> is "all of these", <@ is "only these".
create temp table t (id int, tags text[]);
insert into t values (1, '{football,tournament}'), (2, '{football}'), (3, '{tournament,transfer}'), (4, '{}');
select id, tags,
       tags && array['football','tournament'] as any_of,
       tags @> array['football','tournament'] as all_of,
       tags <@ array['football','tournament'] as only_these
from t order by id;
-- A NULL element and an empty array.
select '{}'::text[] && array['football'] as empty_overlaps, '{}'::text[] <@ array['football'] as empty_contained;
