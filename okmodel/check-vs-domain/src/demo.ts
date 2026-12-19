import { OkmError } from "okmodel";
import { connect } from "okmodel/pg/postgresjs";
import { app } from "./schema.ts";

const db = connect(process.env.DATABASE_URL!, { schema: app });

console.log(JSON.stringify(await db.customers.insert({ email: "ali@example.com", country: "SA", discountPct: "10" })));

const attempts: [string, () => Promise<unknown>][] = [
  ["table check", () => db.customers.insert({ email: "sara@example.com", country: "SA", discountPct: "150" })],
  ["domain check", () => db.invoices.insert({ billingEmail: "ali@example" })],
];
for (const [label, run] of attempts) {
  try {
    await run();
  } catch (error) {
    const e = OkmError.from(error);
    console.log(label, JSON.stringify({ code: e.code, kind: e.kind, constraint: e.constraint, table: e.table, columns: e.columns, http: e.toHttp() }));
  }
}
await db.close();
