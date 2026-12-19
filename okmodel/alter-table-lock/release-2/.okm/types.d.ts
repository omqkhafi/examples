/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Orders {
  readonly id: string;
  readonly customer: string;
  readonly qty: number;
  readonly note: string | null;
}

export interface OrdersInsert {
  readonly customer: string;
  readonly qty: number;
  readonly note?: string | null;
}

export interface OrdersUpdate {
  readonly customer?: string;
  readonly qty?: number;
  readonly note?: string | null;
}

export interface Rows {
  readonly orders: Orders;
}

export interface Inserts {
  readonly orders: OrdersInsert;
}

export interface Updates {
  readonly orders: OrdersUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "orders",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "orders";
