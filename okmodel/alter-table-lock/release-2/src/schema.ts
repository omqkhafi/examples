import { schema, table, t } from "okmodel/pg";

// Release 2: adds an optional note.
export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  qty: t.integer(),
  note: t.text().nullable(),
});

export const app = schema({ tables: [orders] });
