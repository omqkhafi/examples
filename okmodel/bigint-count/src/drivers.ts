// Driver-level behaviour of int8 (bigint) values: postgres.js first, then node-postgres.
import postgres from "postgres";
import pg from "pg";

const url = process.env.DATABASE_URL;
if (url === undefined || url.length === 0) throw new Error("DATABASE_URL is required");

const sql = postgres(url, { onnotice: () => {} });

console.log("# postgres.js, default types");
const [row] = await sql`select count(*) as n from demo_orders`;
console.log(row, typeof row.n);
console.log("n + 1 =", row.n + 1);

const [big] = await sql`select 9007199254740993::bigint as v`;
console.log("bigint text:", big.v, "Number():", Number(big.v));

console.log("# postgres.js, types: { bigint: postgres.BigInt }");
const sqlBig = postgres(url, { types: { bigint: postgres.BigInt }, onnotice: () => {} });
const [counted] = await sqlBig`select count(*) as n from demo_orders`;
console.log(counted);
try {
  console.log(JSON.stringify(counted));
} catch (error) {
  console.log(`${(error as Error).name}: ${(error as Error).message}`);
}

console.log("# fix A: cast in SQL");
const [cast] = await sql`select count(*)::int as n from demo_orders`;
console.log(cast, typeof cast.n);

console.log("# fix B: convert at the edge, refuse what does not fit");
function toSafeNumber(text: string): number {
  const value = Number(text);
  if (!Number.isSafeInteger(value)) throw new RangeError(`${text} is not a safe integer`);
  return value;
}
console.log(toSafeNumber(row.n));
try {
  toSafeNumber(big.v);
} catch (error) {
  console.log(`${(error as Error).name}: ${(error as Error).message}`);
}

console.log("# fix B with postgres.js: a custom type for int8 (OID 20)");
const sqlChecked = postgres(url, {
  types: { int8: { to: 20, from: [20], serialize: String, parse: toSafeNumber } },
  onnotice: () => {},
});
console.log(await sqlChecked`select count(*) as n from demo_orders`.then(([r]) => r));
try {
  await sqlChecked`select 9007199254740993::bigint as v`;
} catch (error) {
  console.log(`${(error as Error).name}: ${(error as Error).message}`);
}
await sqlChecked.end();

console.log("# fix C: BigInt in code, a string in JSON");
const json = JSON.stringify(counted, (_key, value) => (typeof value === "bigint" ? value.toString() : value));
console.log(json);

console.log("# node-postgres, default types");
const client = new pg.Client({ connectionString: url });
await client.connect();
const result = await client.query("select count(*) as n, count(*)::int as i from demo_orders");
console.log(result.rows[0]);

console.log("# node-postgres, a parser for int8 (OID 20) on this client only");
const types = {
  getTypeParser: (oid: number, format?: "text" | "binary") =>
    oid === 20 ? (text: string) => toSafeNumber(text) : pg.types.getTypeParser(oid, format),
};
const parsed = new pg.Client({ connectionString: url, types });
await parsed.connect();
console.log((await parsed.query("select count(*) as n from demo_orders")).rows[0]);
try {
  await parsed.query("select 9007199254740993::bigint as v");
} catch (error) {
  console.log(`${(error as Error).name}: ${(error as Error).message}`);
}

await parsed.end();
await client.end();
await sqlBig.end();
await sql.end();
