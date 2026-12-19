import { connect } from "okmodel/pg/postgresjs";
import { between, explain } from "okmodel/pg";
import { app } from "./schema.ts";

await using db = connect(process.env.DATABASE_URL!, { schema: app });

const june1 = db.events_log.find({
  where: { createdAt: between("2026-06-01T00:00:00Z", "2026-06-01T23:59:59.999Z") },
  orderBy: { id: "asc" },
  limit: 10000,
});
console.log("rows:", (await june1).length);
const result = await explain(db.events_log, june1);
console.log(result.text);
console.log(result.plan?.map((line) => line.replace(/\s*\(cost=[^)]*\)/g, "")).join("\n"));
