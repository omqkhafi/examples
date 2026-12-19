import { index, schema, table, t } from "okmodel/pg";

export const events = table(
  "events",
  { id: t.identity(), email: t.text(), kind: t.text(), amountCents: t.integer() },
  { indexes: (c) => [index(c.email)] },
);

export const app = schema({ tables: [events] });
