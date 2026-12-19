import { schema, table, t } from "okmodel/pg";

// Default bigint codec: ids and bigint columns read as decimal strings.
// cents opts into a JavaScript number, which OKModel refuses past a safe integer.
export const orders = table("orders", {
  id: t.identity(),
  customer: t.text(),
  cents: t.bigint({ as: "number" }),
});

// A JavaScript bigint, for code that needs exact 64-bit arithmetic.
export const ledger = table("ledger", {
  id: t.identity({ as: "bigint" }),
  amount: t.bigint({ as: "bigint" }),
});

export const app = schema({ tables: [orders, ledger] });
