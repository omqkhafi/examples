-- What type does Postgres give each aggregate?
select pg_typeof(count(*))      as count_type,
       pg_typeof(sum(x::int))   as sum_int_type,
       pg_typeof(sum(x::bigint)) as sum_bigint_type,
       pg_typeof(avg(x::int))   as avg_int_type
from generate_series(1, 3) as x;

-- The largest bigint is far past what a JavaScript number holds exactly.
select 9223372036854775807::bigint as max_bigint, 9007199254740993::bigint as past_safe;

-- A cast to integer is safe until 2,147,483,647, then it fails loudly.
select count(*)::int as n from generate_series(1, 3);
select 3000000000::bigint::int;
