// Advisory locks through a connection pool: the session lock pitfall, and two safe shapes.
import postgres from "postgres";

const t0 = performance.now();
const at = () => `[${((performance.now() - t0) / 1000).toFixed(2)}s]`;
const KEY = "nightly-report";

console.log("## session lock through a pool of one connection");
{
  const sql = postgres(process.env.DATABASE_URL!, { max: 1 });
  const start = async (name: string) => {
    const [{ ok }] = await sql`select pg_try_advisory_lock(hashtextextended(${KEY}, 0)) as ok`;
    console.log(`${at()} ${name}: pg_try_advisory_lock = ${ok}${ok ? ", job runs" : ", skip"}`);
  };
  await start("request 1"); // the connection goes back to the pool, still holding the lock
  await start("request 2"); // same connection: the lock is reentrant, so this is true too
  await sql.end();
}

console.log("## unlock on another pooled connection");
{
  const sql = postgres(process.env.DATABASE_URL!, { max: 2, onnotice: (n) => console.log(`${at()} notice: ${n.message}`) });
  const a = await sql.reserve();
  const b = await sql.reserve();
  await a`select pg_try_advisory_lock(hashtextextended(${KEY}, 0))`;
  const [{ unlocked }] = await b`select pg_advisory_unlock(hashtextextended(${KEY}, 0)) as unlocked`;
  const [{ held }] = await b`select count(*)::int as held from pg_locks where locktype = 'advisory'`;
  console.log(`${at()} unlock from the other connection = ${unlocked}; advisory locks still held: ${held}`);
  a.release();
  b.release();
  await sql.end();
}

console.log("## fix 1: transaction lock inside the transaction that does the work");
{
  const sql = postgres(process.env.DATABASE_URL!, { max: 2 });
  const job = (name: string) =>
    sql.begin(async (tx) => {
      const [{ ok }] = await tx`select pg_try_advisory_xact_lock(hashtextextended(${KEY}, 0)) as ok`;
      console.log(`${at()} ${name}: pg_try_advisory_xact_lock = ${ok}${ok ? ", job runs" : ", skip"}`);
      if (ok) await Bun.sleep(1000); // the job's work, in the transaction
    });
  await Promise.all([job("request 1"), Bun.sleep(100).then(() => job("request 2"))]);
  await job("request 3 after commit");
  await sql.end();
}

console.log("## fix 2: session lock on a reserved connection, unlocked in finally");
{
  const sql = postgres(process.env.DATABASE_URL!, { max: 2 });
  const job = async (name: string) => {
    const conn = await sql.reserve();
    try {
      const [{ ok }] = await conn`select pg_try_advisory_lock(hashtextextended(${KEY}, 0)) as ok`;
      console.log(`${at()} ${name}: pg_try_advisory_lock = ${ok}${ok ? ", job runs" : ", skip"}`);
      if (!ok) return;
      try {
        await Bun.sleep(1000); // the job's work, outside any transaction
      } finally {
        await conn`select pg_advisory_unlock(hashtextextended(${KEY}, 0))`;
      }
    } finally {
      conn.release();
    }
  };
  await Promise.all([job("request 1"), Bun.sleep(100).then(() => job("request 2"))]);
  await job("request 3 after unlock");
  await sql.end();
}
