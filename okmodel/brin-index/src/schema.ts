import { index, schema, table, t } from "okmodel/pg";

export const eventsLog = table(
  "events_log",
  {
    id: t.identity(),
    createdAt: t.timestamptz(),
    deviceId: t.integer(),
    reading: t.numeric(),
  },
  { indexes: (c) => [index(c.createdAt).using("brin").with({ pages_per_range: 32 })] },
);

export const app = schema({ tables: [eventsLog] });
