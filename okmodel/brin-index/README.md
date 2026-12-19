# When should I use a BRIN index in Postgres?

2,000,000 append-only rows, a btree and a BRIN index on `created_at` with `EXPLAIN (ANALYZE, BUFFERS)` and sizes, the same BRIN index on shuffled rows, unsummarized new rows, and the OKModel declaration.

Needs PostgreSQL 15 or later, `psql`, and Bun 1.4.4 or later.

```sh
bun install
DATABASE_URL=postgres://user:pass@localhost:5432/empty_db ./run.sh
```

The database must be empty.
