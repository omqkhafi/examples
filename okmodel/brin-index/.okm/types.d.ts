/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface EventsLog {
  readonly id: string;
  readonly createdAt: string;
  readonly deviceId: number;
  readonly reading: string;
}

export interface EventsLogInsert {
  readonly createdAt: string;
  readonly deviceId: number;
  readonly reading: string;
}

export interface EventsLogUpdate {
  readonly createdAt?: string;
  readonly deviceId?: number;
  readonly reading?: string;
}

export interface Rows {
  readonly events_log: EventsLog;
}

export interface Inserts {
  readonly events_log: EventsLogInsert;
}

export interface Updates {
  readonly events_log: EventsLogUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "events_log",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "events_log";
