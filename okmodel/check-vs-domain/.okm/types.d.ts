/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Customers {
  readonly id: string;
  readonly email: unknown;
  readonly country: string;
  readonly discountPct: string;
}

export interface CustomersInsert {
  readonly email: unknown;
  readonly country: string;
  readonly discountPct?: string;
}

export interface CustomersUpdate {
  readonly email?: unknown;
  readonly country?: string;
  readonly discountPct?: string;
}

export interface Invoices {
  readonly id: string;
  readonly billingEmail: unknown | null;
}

export interface InvoicesInsert {
  readonly billingEmail?: unknown | null;
}

export interface InvoicesUpdate {
  readonly billingEmail?: unknown | null;
}

export interface Rows {
  readonly customers: Customers;
  readonly invoices: Invoices;
}

export interface Inserts {
  readonly customers: CustomersInsert;
  readonly invoices: InvoicesInsert;
}

export interface Updates {
  readonly customers: CustomersUpdate;
  readonly invoices: InvoicesUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "customers" | "invoices",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "customers" | "invoices";
