import { schema, table, t } from "okmodel/pg";

// Release 1: orders with a customer and a quantity.
export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  qty: t.integer(),
});

export const app = schema({ tables: [orders] });
