/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Orders {
  readonly id: string;
  readonly customer: string;
  readonly cents: number;
}

export interface OrdersInsert {
  readonly customer: string;
  readonly cents: number;
}

export interface OrdersUpdate {
  readonly customer?: string;
  readonly cents?: number;
}

export interface Ledger {
  readonly id: bigint;
  readonly amount: bigint;
}

export interface LedgerInsert {
  readonly amount: bigint;
}

export interface LedgerUpdate {
  readonly amount?: bigint;
}

export interface Rows {
  readonly orders: Orders;
  readonly ledger: Ledger;
}

export interface Inserts {
  readonly orders: OrdersInsert;
  readonly ledger: LedgerInsert;
}

export interface Updates {
  readonly orders: OrdersUpdate;
  readonly ledger: LedgerUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "orders" | "ledger",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "orders" | "ledger";
