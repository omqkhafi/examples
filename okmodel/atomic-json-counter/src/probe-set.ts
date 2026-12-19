// Not in the article: what `set` accepts beyond the four operators (backlog evidence).
import { OkmError } from "okmodel";
import { connect } from "okmodel/pg/postgresjs";
import { fragment, ident, json } from "okmodel/pg";
import { app } from "./schema.ts";

await using db = connect(process.env.DATABASE_URL!, { schema: app });
const [r] = await db.accounts.find({ limit: 1 });
try {
  const i = await db.accounts.update({ where: { id: r!.id }, set: { prefs: fragment`${ident("prefs")} - 'theme'` as never } }).inspect();
  console.log("fragment in set:", i.statements[0]!.text);
} catch (e) {
  const x = OkmError.from(e);
  console.log("fragment in set:", x.code, x.message);
}
const res = await db.accounts.update({ where: { id: r!.id }, set: { prefs: json.set(["notify", "email"], true) } });
console.log("json.set under a missing parent, result:", JSON.stringify(res));
