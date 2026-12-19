import { Hono } from "hono";
import type { ContentfulStatusCode } from "hono/utils/http-status";
import { OkmError } from "okmodel";
import { db } from "./db.ts";

export const app = new Hono();

app.get("/stats", async (c) => {
  const orders = await db.orders.count();
  const [totals] = await db.orders.aggregate({ select: { cents: { sum: "cents" } } });
  return c.json({ orders, cents: totals?.cents ?? 0 });
});

app.get("/orders", async (c) => c.json(await db.orders.find({ orderBy: { id: "asc" }, limit: 50 })));

// ledger reads JavaScript bigints, which JSON.stringify refuses.
app.get("/ledger", async (c) => c.json(await db.ledger.find({ orderBy: { id: "asc" }, limit: 50 })));

app.onError((error, c) => {
  console.log(`onError: ${error.name}: ${error.message}`);
  const { status, body } = OkmError.from(error).toHttp();
  return c.json(body, status as ContentfulStatusCode);
});
