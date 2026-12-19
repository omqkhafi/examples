# How do I change a column type in Postgres without a long table rewrite?

`./run.sh` with `DATABASE_URL` pointing at an EMPTY database (PostgreSQL 15+, psql, Bun 1.4.4+). It builds 2,000,000 rows and shows which `ALTER COLUMN ... TYPE` changes rewrite the table (`pg_relation_filenode`), a reader blocked by `alter column id type bigint`, and expand/contract (trigger, batched backfill, `CREATE INDEX CONCURRENTLY`, `NOT VALID` check, short swap). Then OKModel's `okm generate` for the same change (OKM1524/OKM1538). Expect about 40 s and 1 GB of disk.
