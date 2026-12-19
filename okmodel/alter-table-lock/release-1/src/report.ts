import { connect } from "okmodel/pg/postgresjs";
import { app } from "./schema.ts";

const pause = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
const started = Date.now();
const at = () => `[${((Date.now() - started) / 1000).toFixed(2)}s]`;

// A report that reads orders, then does 3 s of other work inside the transaction.
await using db = connect(process.env.DATABASE_URL!, {
  schema: app,
  max: 1,
  timeouts: { idleInTransaction: 500 },
});
try {
  await db.tx(async (tx) => {
    console.log(at(), "report rows", await tx.orders.count());
    await pause(3000);
    console.log(at(), "report rows again", await tx.orders.count());
  });
} catch (error) {
  console.log(at(), (error as Error).message);
}
