/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Events {
  readonly id: string;
  readonly email: string;
  readonly kind: string;
  readonly amountCents: number;
}

export interface EventsInsert {
  readonly email: string;
  readonly kind: string;
  readonly amountCents: number;
}

export interface EventsUpdate {
  readonly email?: string;
  readonly kind?: string;
  readonly amountCents?: number;
}

export interface Rows {
  readonly events: Events;
}

export interface Inserts {
  readonly events: EventsInsert;
}

export interface Updates {
  readonly events: EventsUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "events",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "events";
