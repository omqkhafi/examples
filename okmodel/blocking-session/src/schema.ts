import { schema, table, t } from "okmodel/pg";

export const orders = table("orders", { id: t.integer().primaryKey(), status: t.text() });

export const app = schema({ tables: [orders] });
