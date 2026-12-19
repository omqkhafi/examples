import { schema, table, t } from "okmodel/pg";

export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  region: t.text().default("unknown"),
});

export const app = schema({ tables: [orders] });
