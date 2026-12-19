import { contains, explain, overlaps } from "okmodel/pg";
import { db } from "./db.ts";

await db.posts.insert([
  { title: "Final tonight", tags: ["football", "tournament"] },
  { title: "Training notes", tags: ["football"] },
  { title: "New striker", tags: ["transfer"] },
]);

const anyOf = await db.posts.find({ where: { tags: overlaps(["tournament", "transfer"]) }, orderBy: { id: "asc" }, limit: 20 });
console.log("any of  ", anyOf.map((p) => p.title).join(" | "));
const allOf = await db.posts.find({ where: { tags: contains(["football", "tournament"]) }, orderBy: { id: "asc" }, limit: 20 });
console.log("all of  ", allOf.map((p) => p.title).join(" | "));

const plan = await explain(db.posts, db.posts.find({ where: { tags: overlaps(["tournament", "transfer"]) }, limit: 20 }));
console.log(plan.text);
console.log(JSON.stringify(plan.params));
console.log(plan.plan?.map((line) => line.replace(/\s+\(cost=[^)]*\)/g, "")).join("\n"));
await db.close();
