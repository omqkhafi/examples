import { schema, table, t } from "okmodel/pg";

export const accounts = table("accounts", {
  id: t.identity(),
  name: t.text(),
  credits: t.integer(),
  prefs: t.jsonb<Record<string, unknown>>().nullable(),
  tags: t.text().array(),
});

export const app = schema({ tables: [accounts] });
