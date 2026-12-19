# Should I use a CHECK constraint or a domain to enforce a rule in Postgres?

Plain Postgres in `sql/`, then the same rules declared with OKModel. Runs on Bun; you can adapt it to Node or any other provider.

## Requirements
- [Bun](https://bun.sh/docs/installation) 1.4.4 or later
- [PostgreSQL](https://www.postgresql.org/download/) 15 or later and `psql`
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
| `sql/problem.sql` | A COPY import that stores bad rows |
| `sql/fixes.sql` | Table checks, a two-column check, a domain, NULL, changing a domain rule, error fields |
| `sql/existing.sql` | `NOT VALID` then `VALIDATE` on a table with bad rows |
| `src/schema.ts`, `migrations/0001_init.sql` | OKModel `checks` and `t.domain` |
| `src/demo.ts` | The OkmError for each kind of violation |
