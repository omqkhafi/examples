export type jsonb<T> = T;

/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Accounts {
  readonly id: string;
  readonly name: string;
  readonly credits: number;
  readonly prefs: jsonb<Record<string, unknown>> | null;
  readonly tags: readonly (string)[];
}

export interface AccountsInsert {
  readonly name: string;
  readonly credits: number;
  readonly prefs?: jsonb<Record<string, unknown>> | null;
  readonly tags: readonly (string)[];
}

export interface AccountsUpdate {
  readonly name?: string;
  readonly credits?: number;
  readonly prefs?: jsonb<Record<string, unknown>> | null;
  readonly tags?: readonly (string)[];
}

export interface Rows {
  readonly accounts: Accounts;
}

export interface Inserts {
  readonly accounts: AccountsInsert;
}

export interface Updates {
  readonly accounts: AccountsUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "accounts",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "accounts";
