/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Customers {
  readonly id: string;
  readonly name: string;
}

export interface CustomersInsert {
  readonly name: string;
}

export interface CustomersUpdate {
  readonly name?: string;
}

export interface Orders {
  readonly id: string;
  readonly customerId: string;
  readonly totalCents: number;
}

export interface OrdersInsert {
  readonly customerId: string;
  readonly totalCents: number;
}

export interface OrdersUpdate {
  readonly customerId?: string;
  readonly totalCents?: number;
}

export interface Rows {
  readonly customers: Customers;
  readonly orders: Orders;
}

export interface Inserts {
  readonly customers: CustomersInsert;
  readonly orders: OrdersInsert;
}

export interface Updates {
  readonly customers: CustomersUpdate;
  readonly orders: OrdersUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "customers" | "orders",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "customers" | "orders";
