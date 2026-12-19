import { defineConfig } from "okmodel/migrate";

export default defineConfig({
  schema: "./src/schema.ts",
  migrations: "./migrations",
  database: process.env.DATABASE_URL!,
  timeouts: {
    lock: 500, // lock_timeout for one attempt, in ms
    statement: 15000, // statement_timeout once the lock is held, in ms
  },
});
