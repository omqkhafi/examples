# count(*) as a string, and BigInt in JSON

The types Postgres gives aggregates, what postgres.js and node-postgres return for `int8`, three fixes without an ORM, and the same columns declared with OKModel. The HTTP routes use Hono on Bun (called with `app.request`, no port needed); you can adapt them to Node or any other provider.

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

Pinned: okmodel 0.12.2, postgres.js 4.2.0, node-postgres 8.23.1, Hono 4.13.23, Bun 1.4.4 or later.

| Path | What it is |
| --- | --- |
| `sql/count-types.sql` | `pg_typeof` of `count`, `sum`, `avg`; the bigint range; `::int` and its overflow |
| `src/drivers.ts` | postgres.js and node-postgres defaults, `postgres.BigInt`, Fix A (`::int`), Fix B (checked parse, per client), Fix C (replacer) |
| `src/schema.ts` | `orders` (string key, `cents` as a number) and `ledger` (`as: "bigint"`) |
| `migrations/0001_init.sql` | Real `okm generate init` output |
| `src/app.ts` | `GET /stats`, `GET /orders`, `GET /ledger` |
| `src/demo.ts` | `count()`, `aggregate`, OKM1210 refusals, and the three routes |
