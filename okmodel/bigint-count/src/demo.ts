import { OkmError } from "okmodel";
import { app } from "./app.ts";
import { db } from "./db.ts";

async function show(label: string, run: () => Promise<unknown>): Promise<void> {
  try {
    console.log(label, await run());
  } catch (error) {
    const e = OkmError.from(error);
    console.log(label, `${e.code} ${e.kind}: ${e.message}`);
  }
}

await db.orders.insert([
  { customer: "Ali", cents: 1250 },
  { customer: "Ali", cents: 800 },
  { customer: "Bob", cents: 4500 },
]);
await db.ledger.insert({ amount: 9007199254740993n });

await show("count():", async () => {
  const n = await db.orders.count();
  return `${n} (${typeof n})`;
});
await show("aggregate:", async () => JSON.stringify(await db.orders.aggregate({ count: true, select: { cents: { sum: "cents" } } })));
await show("first order:", async () => JSON.stringify(await db.orders.one({ where: { customer: "Bob" } })));
await show("cents past a safe integer:", () => db.orders.insert({ customer: "Ali", cents: 2 ** 60 }));
await db.orders.insert({ customer: "Ali", cents: Number.MAX_SAFE_INTEGER });
await show("sum past a safe integer:", () => db.orders.aggregate({ select: { cents: { sum: "cents" } } }));
await db.orders.delete({ where: { cents: Number.MAX_SAFE_INTEGER } });
await show("ledger row:", async () => {
  const row = await db.ledger.one({ where: { amount: 9007199254740993n } });
  return `${typeof row?.id} ${typeof row?.amount} ${String(row?.amount)}`;
});

for (const path of ["/stats", "/orders", "/ledger"]) {
  const response = await app.request(path);
  console.log(`GET ${path}`);
  console.log(response.status, await response.text());
}

await db.close();
