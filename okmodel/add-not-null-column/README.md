# Adding a NOT NULL column to a Postgres table that has rows

The plain-Postgres part is in `sql/`. The OKModel part is two releases of one app, each a separate folder with its own `src/schema.ts` and `migrations/`. The scripts run on Bun; you can adapt them to Node or any other provider. Self-contained runnable example for `omqkhafi/examples/okmodel/add-not-null-column`.

## Requirements

- [Bun](https://bun.sh/docs/installation) 1.4.4 or later
- [PostgreSQL](https://www.postgresql.org/download/) 15 or later, and `psql`
- An **empty** database in `DATABASE_URL`

## Run

```sh
bun install
export DATABASE_URL=postgres://user:pass@localhost:5432/empty_db
./run.sh
```

Pinned: okmodel 0.12.2, postgres.js 4.2.0, Bun 1.4.4 or later. `run.sh` creates and drops a scratch schema `sqldemo` for the SQL part (the SQL tables have a million rows each, so it takes about 10 s), then applies release 1, generates release 2 in temp copies (against an empty `orders`, then against 2,500 rows) and diffs the result with the committed file, and applies release 2.

| Path | What it is |
| --- | --- |
| `sql/add-required.sql` | The `contains null values` error; Fix A, a constant default (filenode unchanged, `attmissingval`), `drop default`, and `default now()` |
| `sql/expand.sql` | Fix B: nullable add, batched backfill in a `DO` block, check `not valid`, validate, `set not null` (with the `DEBUG` line), drop check; then `set not null` without a check for comparison |
| `sql/locks.sql` | The lock each Fix B step takes, read from `pg_locks` |
| `release-1` | `orders (id, customer)`, `0001_init` |
| `release-2` | `region: t.text()`; `0002_add-region` written by `okm generate add-region --fill "orders.region='unknown'"` |
| `release-2-default` | `region: t.text().default("unknown")`; plan only |
