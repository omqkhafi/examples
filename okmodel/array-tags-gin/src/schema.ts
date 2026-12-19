import { index, schema, table, t } from "okmodel/pg";

export const posts = table(
  "posts",
  {
    id: t.identity(),
    title: t.text(),
    tags: t.text().array().default([]),
  },
  { indexes: (c) => [index(c.tags).using("gin")] },
);

export const app = schema({ tables: [posts] });
