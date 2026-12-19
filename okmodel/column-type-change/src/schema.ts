import { schema, table, t } from "okmodel/pg";

export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  note: t.varchar(50).nullable(),
  totalCents: t.integer(),
});

export const app = schema({ tables: [orders] });
