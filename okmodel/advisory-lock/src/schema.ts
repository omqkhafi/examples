import { schema, table, t } from "okmodel/pg";

export const reports = table("reports", { id: t.identity(), day: t.text() });

export const app = schema({ tables: [reports] });
