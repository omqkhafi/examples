import { Lock } from "okmodel/pg/lock";
import { OkmError } from "okmodel";
import { connect } from "okmodel/pg/postgresjs";
import { arr, inc, json } from "okmodel/pg";
import { app } from "./schema.ts";

await using db = connect(process.env.DATABASE_URL!, { schema: app });

async function reset() {
  await db.accounts.delete({ where: { name: "Ali" } });
  const row = await db.accounts.insert({
    name: "Ali",
    credits: 10,
    prefs: { theme: "light", lang: "en" },
    tags: ["early"],
  });
  return row.id;
}
async function show(label: string, id: string) {
  const [row] = await db.accounts.find({ where: { id }, select: ["credits", "prefs", "tags"], limit: 1 });
  console.log(label, JSON.stringify(row));
}

// 1. Read-modify-write in the application: two requests read the same row, then each writes back.
let id = await reset();
const [a, b] = await Promise.all([
  db.accounts.one({ where: { id } }),
  db.accounts.one({ where: { id } }),
]);
await Promise.all([
  db.accounts.update({
    where: { id },
    set: { credits: a!.credits + 1, prefs: { ...a!.prefs, theme: "dark" }, tags: [...a!.tags, "vip"] },
  }),
  db.accounts.update({
    where: { id },
    set: { credits: b!.credits + 1, prefs: { ...b!.prefs, lang: "ar" }, tags: [...b!.tags, "beta"] },
  }),
]);
await show("read-modify-write:", id);

// 2. The same two changes as atomic operators.
id = await reset();
await Promise.all([
  db.accounts.update({
    where: { id },
    set: { credits: inc(1), prefs: json.set(["theme"], "dark"), tags: arr.append("vip") },
  }),
  db.accounts.update({
    where: { id },
    set: { credits: inc(1), prefs: json.set(["lang"], "ar"), tags: arr.append("beta") },
  }),
]);
await show("atomic operators:", id);

// 3. When the new value needs application logic: lock the row while you read it.
id = await reset();
const addCredit = () =>
  db.tx(async (tx) => {
    const [row] = await tx.accounts.find({ where: { id }, lock: Lock.update, limit: 1 });
    await new Promise((resolve) => setTimeout(resolve, 300));
    await tx.accounts.update({ where: { id }, set: { credits: row!.credits + 1 } });
  });
await Promise.all([addCredit(), addCredit()]);
await show("tx + lock: \"update\":", id);
await db.tx(async (tx) => {
  const read = await tx.accounts.find({ where: { id }, lock: Lock.update, limit: 1 }).inspect();
  console.log("locking read:", read.sql.text);
});

// 4. The statement OKModel sends.
const pending = db.accounts.update({
  where: { id },
  set: { credits: inc(1), prefs: json.set(["theme"], "dark"), tags: arr.append("vip") },
});
const [statement] = (await pending.inspect()).statements;
console.log("sql:", statement!.text);
console.log("params:", JSON.stringify(statement!.params));

// 5. Read the new value back in the same statement.
const after = await db.accounts.update(
  { where: { id }, set: { credits: inc(5) } },
  { returning: ["credits"] },
);
console.log("returning:", JSON.stringify(after));

// 6. Edges.
await db.accounts.update({ where: { id }, set: { prefs: null } });
await db.accounts.update({ where: { id }, set: { prefs: json.set(["theme"], "dark") } });
await show("json.set on a NULL document:", id);
await db.accounts.update({ where: { id }, set: { prefs: { theme: "light" } } });
await db.accounts.update({ where: { id }, set: { prefs: json.set(["notify", "email"], true) } });
await show("json.set under a missing parent key:", id);
await db.accounts.update({ where: { id }, set: { tags: arr.append("vip") } });
await db.accounts.update({ where: { id }, set: { tags: arr.append("vip") } });
await show("arr.append('vip') twice:", id);
await db.accounts.update({ where: { id }, set: { tags: arr.remove("vip") } });
await show("arr.remove('vip'):", id);
const removeSql = (await db.accounts.update({ where: { id }, set: { tags: arr.remove("vip") } }).inspect()).statements[0]!.text;
console.log("arr.remove sql:", removeSql);
try {
  await db.accounts.update({ where: { id }, set: { name: inc(1) as never } });
} catch (error) {
  const e = OkmError.from(error);
  console.log("inc on text:", e.code, e.message);
}
