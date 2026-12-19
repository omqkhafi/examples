# When should I use a Postgres advisory lock?

A stuck `locked = true` flag after a crash, `pg_try_advisory_lock` vs `pg_try_advisory_xact_lock`, the reentrant session lock behind a connection pool, and two safe shapes, with psql, postgres.js, and OKModel.

```sh
bun install
DATABASE_URL=postgres://user:pass@localhost:5432/empty_db ./run.sh
```

Needs psql and PostgreSQL 15 or later, Bun 1.4.4 or later. The database must be empty.
