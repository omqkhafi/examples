# How do I find rows that have any of these tags in Postgres?

`./run.sh` with `DATABASE_URL` pointing at an EMPTY database (PostgreSQL 15+, psql, Bun 1.4.4+). It loads 1,000,000 posts, compares &&/@>/<@, shows EXPLAIN (ANALYZE, BUFFERS) before and after a GIN index, the `= ANY` gotcha, a join-table comparison, and the OKModel version. About 25 s.
