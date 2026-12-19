# Bulk-load data into Postgres quickly and safely

Four loaders (postgres.js on Bun; adaptable to Node or another provider), COPY safety cases in `sql/`, and OKModel's array insert.

## Requirements
- [Bun](https://bun.sh/docs/installation) 1.4.4 or later; [PostgreSQL](https://www.postgresql.org/download/) 17 or later for `on_error` (15+ for the rest) and `psql`
- An **empty** database in `DATABASE_URL`

## Run
```sh
bun install
export DATABASE_URL=postgres://user:pass@localhost:5432/empty_db
./run.sh
```
About 20 s. Writes `data/` (a 1M-row CSV) and deletes it at the end. Pinned: okmodel 0.12.2, postgres.js 4.2.0.

| Path | What it is |
| --- | --- |
| `sql/setup.sql` | `events` with a CHECK and an index |
| `src/rows.ts`, `src/load-sql.ts` | 100,000 rows; loop, chunked insert, unnest, COPY FROM STDIN |
| `sql/make-files.sh` | 1M-row CSV and a 5-row CSV with two bad lines |
| `sql/safe.sql` | COPY all-or-nothing, `on_error ignore`, staging table, generated column, indexes after the load |
| `src/schema.ts`, `src/load-okm.ts`, `migrations/` | OKModel table and `insert([...])` |
