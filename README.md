# Omq Khafi Examples

Runnable examples and reproductions for [Omq Khafi](https://github.com/omqkhafi) projects. Each folder is self-contained with its own `README.md`, pinned dependencies, and run script.

## Projects

- **OKModel** (`okmodel/`) — PostgreSQL examples and reproductions for [OKModel](https://github.com/omqkhafi/okmodel) ([docs](https://okm.omqkhafi.dev/)).

## OKModel Examples

| Example | Topic |
| --- | --- |
| [`okmodel/add-foreign-key-without-locking`](./okmodel/add-foreign-key-without-locking) | Add a foreign key to a large Postgres table without blocking writes (`NOT VALID` + `VALIDATE CONSTRAINT`) |
| [`okmodel/add-not-null-column`](./okmodel/add-not-null-column) | Add a NOT NULL column to a Postgres table with existing rows |
| [`okmodel/advisory-lock`](./okmodel/advisory-lock) | When to use a Postgres advisory lock (and why session locks break behind a connection pool) |
| [`okmodel/alter-table-lock`](./okmodel/alter-table-lock) | Why ALTER TABLE hangs and blocks every query (lock queue, `lock_timeout`, retries) |
| [`okmodel/array-tags-gin`](./okmodel/array-tags-gin) | Find rows matching any/all tags with Postgres arrays and GIN indexes (`&&`, `@>`, `<@`) |
| [atomic-json-counter](okmodel/atomic-json-counter) | Update a JSON key, array, or counter in Postgres without losing concurrent updates |
| [audit-log](okmodel/audit-log) | Keep an audit log of row changes in Postgres using triggers and session settings |
| [bigint-count](okmodel/bigint-count) | Why `count(*)` returns a string from Postgres and how to handle `bigint` and `BigInt` in JSON |
| [blocking-session](okmodel/blocking-session) | Find which Postgres session is blocking your query, inspect `pg_locks`, and cancel vs terminate safely |
| [brin-index](okmodel/brin-index) | When to use a BRIN index instead of a btree on append-only time-series tables in Postgres |
| [bulk-load-copy](okmodel/bulk-load-copy) | Bulk-load data into Postgres quickly and safely with `COPY`, chunked inserts, and staging tables |
| [check-vs-domain](okmodel/check-vs-domain) | When to use a `CHECK` constraint vs a Postgres `DOMAIN` to enforce column rules |
| [column-type-change](okmodel/column-type-change) | Change a Postgres column type without a long table rewrite using expand-and-contract |

## Running an example

Each example has its own requirements and instructions in its `README.md`. Most OKModel examples run with [Bun](https://bun.sh/docs/installation) against an empty local PostgreSQL database (`DATABASE_URL`) and can be adapted to Node.js.

## License

MIT