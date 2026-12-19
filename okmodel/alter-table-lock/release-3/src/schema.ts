import { schema, table, t } from "okmodel/pg";

// Release 3: qty becomes a bigint (a table rewrite).
export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  qty: t.bigint(),
  note: t.text().nullable(),
});

export const app = schema({ tables: [orders] });
