# Why does ALTER TABLE hang and block every query in Postgres?

The plain-Postgres part is in `sql/`. The OKModel part is three releases of one app, each a separate checkout with its own `src/schema.ts` and `migrations/`. The scripts run on Bun; you can adapt them to Node or any other provider.

## Requirements

- [Bun](https://bun.sh/docs/installation) 1.4.4 or later
- [PostgreSQL](https://www.postgresql.org/download/) 15 or later, and `psql`
- An **empty** database in `DATABASE_URL`

## Run

```sh
bun install
export DATABASE_URL=postgres://user:pass@localhost:5432/empty_db
./run.sh               # SQL scripts in a scratch schema, then releases 1–3 in order
./generate-check.sh    # regenerates each release's newest migration and diffs it with the committed file
```

Pinned: okmodel 0.12.2, postgres.js 4.2.0, Bun 1.4.4 or later.

| Path | What it is |
| --- | --- |
| `sql/lock-queue.sh` | An idle-in-transaction reader, an `ALTER TABLE` with no `lock_timeout`, then ordinary reads; prints `pg_stat_activity`, `pg_blocking_pids`, and `pg_locks` |
| `sql/lock-timeout.sh` | The same situation with `lock_timeout = '1s'` on the migration |
| `sql/retry.sh` | Self-contained retry loop with `lock_timeout = '300ms'` (the article shows the loop verbatim) |
| `sql/timeouts.sh` | `lock_timeout` vs `statement_timeout`, and `idle_in_transaction_session_timeout` |
| `sql/rewrite.sh` | Which `ALTER TABLE` forms change `relfilenode` |
| `sql/common.sh` | Timing helpers used by the other SQL scripts except `retry.sh` |
| `release-1` | `orders (id, customer, qty)`, `0001_init`; `src/report.ts` for `idleInTransaction` |
| `release-2` | adds nullable `note` (expand); `timeouts.lock` 500 ms in the config |
| `release-3` | `qty` integer → bigint (`-- weight: rewrite`, needs `--ack OKM1524` to generate and `--allow-blocking` to apply on >100,000 rows) |
