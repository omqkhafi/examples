// The same rows through OKModel's insert, which takes an array.
import postgres from "postgres";
import { connect } from "okmodel/pg/postgresjs";
import { app } from "./schema.ts";
import { rows, N } from "./rows.ts";

const db = connect(process.env.DATABASE_URL!, { schema: app });
const sql = postgres(process.env.DATABASE_URL!, { max: 1, onnotice: () => {} });
const input = rows.map((r) => ({ email: r.email, kind: r.kind, amountCents: r.amount_cents }));
const count = async () => (await sql`select count(*)::int as n from events`)[0].n;

async function timed(label: string, load: () => Promise<unknown>) {
  await sql`truncate events`;
  const t0 = performance.now();
  try {
    const out = await load();
    const ms = performance.now() - t0;
    const returned = Array.isArray(out) ? ` returned=${out.length}` : "";
    console.log(`${label.padEnd(44)} ${ms.toFixed(0).padStart(6)} ms  rows=${await count()}${returned}`);
  } catch (e) {
    const err = e as Error & { kind?: string };
    console.log(`${label.padEnd(44)} failed: ${err.kind ?? err.name}: ${err.message.slice(0, 160)}  rows=${await count()}`);
  }
}

console.log(`rows: ${N}`);
const plan = (await (db.events.insert(input) as unknown as { inspect(): Promise<{ statements: { text: string; params: unknown[] }[] }> }).inspect()).statements;
console.log(`inspect(): ${plan.length} statements, ${plan[0].params.length} parameters in the first`);
console.log(`first statement ends with: ...${plan[0].text.slice(-60)}`);
await timed("db.events.insert(all rows)", () => db.events.insert(input));
await timed('insert(all rows, { returning: ["id"] })', () => db.events.insert(input, { returning: ["id"] }));
await sql`alter table events add constraint events_kind_check check (kind in ('purchase', 'refund'))`;
const bad = input.map((r, i) => (i === 90_000 ? { ...r, kind: "chargeback" } : r));
await timed("db.events.insert(all rows), row 90,001 bad", () => db.events.insert(bad));
await sql`alter table events drop constraint events_kind_check`;
await db.close();
await sql.end();
