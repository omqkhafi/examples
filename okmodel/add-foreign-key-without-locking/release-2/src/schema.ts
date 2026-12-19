import { index, schema, table, t } from "okmodel/pg";

export const customers = table("customers", {
  id: t.identity(),
  name: t.text(),
});

// Release 2: orders.customerId now references customers.
export const orders = table(
  "orders",
  { id: t.identity(), customerId: t.bigint().references("customers"), totalCents: t.integer() },
  { indexes: (c) => [index(c.customerId)] },
);

export const app = schema({ tables: [customers, orders] });
