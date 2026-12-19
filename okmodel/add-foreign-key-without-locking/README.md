# Add a foreign key to a big Postgres table without blocking writes

Repro for `../add-foreign-key-large-table-without-blocking-writes-postgres.md`. Plain Postgres in `sql/` (scratch schema `sqldemo`), then OKModel adding `orders.customerId -> customers`. Runs on Bun; adaptable to Node or another provider. Self-contained, so it can move to `omqkhafi/examples/okmodel/add-foreign-key-large-table-without-blocking-writes-postgres/`.

## Requirements
- [Bun](https://bun.sh/docs/installation) 1.4.4 or later; [PostgreSQL](https://www.postgresql.org/download/) 15 or later and `psql`; `awk`
- An **empty** database in `DATABASE_URL`, with about 2 GB free (20M + 10M rows)

## Run
```sh
bun install
export DATABASE_URL=postgres://user:pass@localhost:5432/empty_db
./run.sh
```
About 90 s. Pinned: okmodel 0.12.2, postgres.js 4.2.0.

| Path | What it is |
| --- | --- |
| `sql/setup.sql` | 200,000 customers, 20,000,000 orders, 3 orphan orders |
| `sql/with-writers.sh` | Runs one migration statement while an insert and an update arrive 0.3 s later; prints their waits |
| `sql/locks.sql` | Locks held by `add … not valid` |
| `sql/not-valid.sql` | NOT VALID add, new writes refused, VALIDATE failing, orphan query |
| `sql/repair.sql` | Placeholder customer for orphans |
| `sql/check.sql` | The same for a CHECK |
| `release-1/`, `release-2/` | OKModel before/after the reference; `release-2/migrations/0002_*` is written by run.sh |
