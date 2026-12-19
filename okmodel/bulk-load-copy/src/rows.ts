// 100,000 sign-up events, built in memory the same way for every method.
export type Row = { email: string; kind: string; amount_cents: number };
export const N = Number(process.env.ROWS ?? 100_000);
export const rows: Row[] = Array.from({ length: N }, (_, i) => ({
  email: `user${i + 1}@example.com`,
  kind: i % 10 === 0 ? "refund" : "purchase",
  amount_cents: (i * 37) % 50_000,
}));
