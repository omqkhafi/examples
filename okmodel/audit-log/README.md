# How do I keep an audit log of row changes in Postgres?

Runs on Bun; you can adapt it to Node or any other provider.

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
Pinned: okmodel 0.12.2, postgres.js 4.2.0.

| Path | What it is |
| --- | --- |
| `sql/problem.sql` | History written by the app misses a psql update |
| `sql/audit.sql` | `audit_log`, generic `audit_row()` trigger, actor via `app.user_id`, rollback, TRUNCATE |
| `sql/bulk.sql` | 20,000-row update: no trigger, row trigger, statement trigger; history index plans |
| `src/schema.ts` | The same table, function, and trigger with `okmodel/fn` |
| `src/demo.ts` | `sessionSettings` + `db.with()` sets the actor |
| `migrations/0001_init.sql` | Real `okm generate init` output |
