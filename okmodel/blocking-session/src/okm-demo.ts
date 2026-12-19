import { Lock, Wait } from "okmodel/pg/lock";
// A worker (postgres.js) holds order 1. OKModel reads it with lock: Lock.update and wait: Wait.nowait, then "skip".
import { OkmError } from "okmodel";
import { connect } from "okmodel/pg/postgresjs";
import postgres from "postgres";
import { app } from "./schema.ts";

// Name the app's sessions so pg_stat_activity shows who they are. Without it they report "okmodel".
const url = new URL(process.env.DATABASE_URL!);
url.searchParams.set("application_name", "billing-api");
await using db = connect(url.toString(), { schema: app });
await using plain = connect(process.env.DATABASE_URL!, { schema: app });
await plain.orders.count();
await db.orders.insert([{ id: 1, status: "new" }, { id: 2, status: "new" }]);

const worker = postgres(process.env.DATABASE_URL!, { max: 2, connection: { application_name: "worker" } });
let release = (): void => undefined;
const held = new Promise<void>((r) => (release = r));
let locked = (): void => undefined;
const isLocked = new Promise<void>((r) => (locked = r));
const holder = worker.begin(async (tx) => {
  await tx`update orders set status = 'paid' where id = 1`;
  locked();
  await held;
});
await isLocked;

await db
  .tx(async (tx) => {
    const t0 = performance.now();
    await tx.orders.find({ where: { id: 1 }, limit: 1, lock: Lock.update, wait: Wait.nowait });
    console.log(`nowait: got the row after ${(performance.now() - t0).toFixed(0)} ms`);
  })
  .catch((error) => {
    const e = OkmError.from(error);
    console.log(`nowait: ${e.kind} ${e.sqlstate} retryable=${e.retryable} ${e.message}`);
  });

await db.tx(async (tx) => {
  const rows = await tx.orders.find({ orderBy: { id: "asc" }, limit: 2, lock: Lock.update, wait: Wait.skip });
  console.log(`skip: got ids ${JSON.stringify(rows.map((r) => r.id))}`);
});

const names = await worker`select distinct application_name from pg_stat_activity
                           where datname = current_database() and backend_type = 'client backend' order by 1`;
console.log(`application_name values: ${JSON.stringify(names.map((r) => r.application_name))}`);
release();
await holder;
await worker.end();
