# How do I see which session is blocking my query in Postgres?

A row lock held by an idle transaction, a chain of waiters, the who-blocks and root-blocker queries, `pg_locks`, cancel vs terminate, and OKModel `nowait` / `skip`. `sql/visibility.sh` is separate and needs a superuser.

```sh
bun install
DATABASE_URL=postgres://user:pass@localhost:5432/empty_db ./run.sh
```

Needs psql and PostgreSQL 15 or later, Bun 1.4.4 or later. The database must be empty.
