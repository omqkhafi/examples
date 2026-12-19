/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Reports {
  readonly id: string;
  readonly day: string;
}

export interface ReportsInsert {
  readonly day: string;
}

export interface ReportsUpdate {
  readonly day?: string;
}

export interface Rows {
  readonly reports: Reports;
}

export interface Inserts {
  readonly reports: ReportsInsert;
}

export interface Updates {
  readonly reports: ReportsUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "reports",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "reports";
