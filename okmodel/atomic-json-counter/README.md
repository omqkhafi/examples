# Lost updates: JSON key, array append, counter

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

`run.sh` runs the two-session scripts in a scratch schema (`sqldemo`, dropped afterwards), applies `migrations/0001_init.sql` with `okm migrate apply`, then runs `src/demo.ts` and `src/probe-set.ts`.

Pinned: okmodel 0.12.2, postgres.js 4.2.0, Bun 1.4.4 or later.

| Path | What it is |
| --- | --- |
| `sql/setup.sql` | The `accounts` row (Ali, 10 credits) |
| `sql/pair.sh` | Runs two `psql` sessions, B 0.2 s after A, and prints the row |
| `sql/rmw-*.sql` | Read, wait 0.5 s, write back a value computed from the read |
| `sql/atomic-a.sql`, `sql/atomic-b.sql` | `credits + 1`, `jsonb_set`, `array_append` in the UPDATE |
| `sql/forupdate-credits.sql`, `sql/rr-credits.sql` | Read-modify-write with `FOR UPDATE`, and under `REPEATABLE READ` |
| `sql/caveats.sql` | NULL documents, missing parents, shallow `\|\|`, JSON array append, key removal |
| `src/schema.ts`, `src/demo.ts` | The same with OKModel: `inc`, `json.set`, `arr.append`, `arr.remove`, `lock: Lock.update` |
| `src/probe-set.ts` | Not in the article: a fragment in `set`, `json.set` under a missing parent |
| `migrations/0001_init.sql` | Real `okm generate init` output |
