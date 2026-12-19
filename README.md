# Omq Khafi Examples

Runnable examples and reproductions for [Omq Khafi](https://github.com/omqkhafi) projects. Each folder is self-contained with its own `README.md`, pinned dependencies, and run script.

## Projects

- **OKModel** (`okmodel/`) — PostgreSQL examples and reproductions for [OKModel](https://github.com/omqkhafi/okmodel) ([docs](https://okm.omqkhafi.dev/)).

## OKModel Examples

| Example | Topic |
| --- | --- |
| [`okmodel/add-foreign-key-without-locking`](./okmodel/add-foreign-key-without-locking) | Add a foreign key to a large Postgres table without blocking writes (`NOT VALID` + `VALIDATE CONSTRAINT`) |
| [`okmodel/add-not-null-column`](./okmodel/add-not-null-column) | Add a NOT NULL column to a Postgres table with existing rows |

## Running an example

Each example has its own requirements and instructions in its `README.md`. Most OKModel examples run with [Bun](https://bun.sh/docs/installation) against an empty local PostgreSQL database (`DATABASE_URL`) and can be adapted to Node.js.

## License

MIT