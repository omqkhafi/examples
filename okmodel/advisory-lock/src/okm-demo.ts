// tx.advisoryLock: two runs at once, then a second run with wait: Wait.skip.
import { connect } from "okmodel/pg/postgresjs";
import { Wait } from "okmodel/pg/lock";
import { app } from "./schema.ts";

await using db = connect(process.env.DATABASE_URL!, { schema: app });
const t0 = performance.now();
const at = () => `[${((performance.now() - t0) / 1000).toFixed(2)}s]`;

const nightly = (name: string) =>
  db
    .tx(async (tx) => {
      await tx.advisoryLock("nightly-report");
      console.log(`${at()} ${name}: has the lock, job runs`);
      await tx.reports.insert({ day: "2026-12-07" });
      await Bun.sleep(1000); // the job's work
    })
    .then(() => console.log(`${at()} ${name}: committed`));

const nightlyOrSkip = (name: string) =>
  db
    .tx(async (tx) => {
      const taken = await tx.advisoryLock("nightly-report", { wait: Wait.skip });
      if (!taken) {
        console.log(`${at()} ${name}: lock not taken, skip`);
        return;
      }
      console.log(`${at()} ${name}: has the lock, job runs`);
      await tx.reports.insert({ day: "2026-12-07" });
      await Bun.sleep(1000); // the job's work
    })
    .then(() => console.log(`${at()} ${name}: committed`));

console.log("## no wait option: the second run waits, then runs too");
await Promise.all([nightly("run 1"), Bun.sleep(100).then(() => nightly("run 2"))]);
console.log(`reports: ${await db.reports.count()}`);
console.log("## wait: Wait.skip on the second run");
await Promise.all([nightlyOrSkip("run 3"), Bun.sleep(100).then(() => nightlyOrSkip("run 4")), Bun.sleep(1100).then(() => nightlyOrSkip("run 5 after commit"))]);
console.log(`reports: ${await db.reports.count()}`);
