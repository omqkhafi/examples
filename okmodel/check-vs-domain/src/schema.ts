import { schema, sql, table, t } from "okmodel/pg";

const emailAddress = t.domain("email_address", t.text(), sql`VALUE ~ '^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$'`);

export const customers = table(
  "customers",
  {
    id: t.identity(),
    email: emailAddress,
    country: t.text(),
    discountPct: t.numeric(5, 2).default("0"),
  },
  {
    checks: {
      country_code: (c) => sql`${c.country} ~ '^[A-Z]{2}$'`,
      discount_range: (c) => sql`${c.discountPct} between 0 and 100`,
    },
  },
);

export const invoices = table("invoices", {
  id: t.identity(),
  billingEmail: emailAddress.nullable(),
});

export const app = schema({ casing: "snake", tables: [customers, invoices] });
