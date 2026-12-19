import { schema, table, t } from "okmodel/pg";

export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  note: t.varchar(200).nullable(),
  totalCents: t.bigint(),
});

export const app = schema({ tables: [orders] });
