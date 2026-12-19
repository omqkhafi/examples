import { connect } from "okmodel/pg/postgresjs";
import { sessionSettings } from "okmodel/session";
import { app } from "./schema.ts";

const session = sessionSettings({
  userId: { name: "app.user_id", type: "text" },
});

await using db = connect(process.env.DATABASE_URL!, { schema: app, session });

// A request from Ali: the user id goes into app.user_id for that one transaction.
const asAli = db.with({ userId: "ali" });
const ali = await asAli.customers.insert({ email: "ali@example.com", plan: "pro" });
await asAli.customers.update({ where: { id: ali.id }, set: { plan: "team" } });

// A write with no user (a script, a job): actor stays NULL.
await db.customers.update({ where: { id: ali.id }, set: { plan: "free" } });

// Two writes inside one transaction share one txid in the log.
await asAli.tx(async (tx) => {
  await tx.customers.update({ where: { id: ali.id }, set: { plan: "pro" } });
  await tx.customers.insert({ email: "sara@example.com", plan: "pro" });
});

const rows = await db.audit_log.find({ where: { tableName: "customers" }, orderBy: { id: "asc" }, limit: 50 });
for (const row of rows) {
  console.log(JSON.stringify({ actor: row.actor, op: row.op, rowId: row.rowId, old: row.oldValues, new: row.newValues, sameTx: row.txid === rows.at(-1)?.txid }));
}
