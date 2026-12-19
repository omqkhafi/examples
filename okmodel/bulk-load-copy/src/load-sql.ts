// Four ways to load the same rows with postgres.js, into sqldemo.events. Adaptable to Node.
import postgres from "postgres";
import { Readable } from "node:stream";
import { pipeline } from "node:stream/promises";
import { rows, N } from "./rows.ts";

const sql = postgres(process.env.DATABASE_URL!, { max: 1, connection: { search_path: "sqldemo" }, onnotice: () => {} });

async function timed(label: string, load: () => Promise<unknown>) {
  await sql`truncate events`;
  const t0 = performance.now();
  await load();
  const ms = performance.now() - t0;
  const [{ count }] = await sql`select count(*)::int as count from events`;
  console.log(`${label.padEnd(34)} ${ms.toFixed(0).padStart(6)} ms  rows=${count}  ${Math.round(N / (ms / 1000))} rows/s`);
}

console.log(`rows: ${N}`);
await timed("A. one insert per row", async () => {
  for (const r of rows) await sql`insert into events (email, kind, amount_cents) values (${r.email}, ${r.kind}, ${r.amount_cents})`;
});
await timed("B. multi-row insert, 1,000 a time", async () => {
  for (let i = 0; i < N; i += 1000) await sql`insert into events ${sql(rows.slice(i, i + 1000), "email", "kind", "amount_cents")}`;
});
await timed("C. one insert ... select unnest()", async () => {
  await sql`insert into events (email, kind, amount_cents)
            select * from unnest(${rows.map((r) => r.email)}::text[], ${rows.map((r) => r.kind)}::text[], ${rows.map((r) => r.amount_cents)}::int[])`;
});
await timed("D. copy from stdin", async () => {
  const tsv = rows.map((r) => `${r.email}\t${r.kind}\t${r.amount_cents}\n`);
  const writable = await sql`copy events (email, kind, amount_cents) from stdin`.writable();
  await pipeline(Readable.from(tsv), writable);
});
try {
  await sql`truncate events`;
  await sql`insert into events ${sql(rows, "email", "kind", "amount_cents")}`;
  console.log("all rows in one multi-row insert: ok");
} catch (e) {
  console.log(`all rows in one multi-row insert: ${(e as Error).message}`);
}
await sql.end();
