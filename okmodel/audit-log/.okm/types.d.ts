export type jsonb<T> = T;

/**
 * Row types emitted from the schema.
 * Mode: emitted.
 */

export interface Customers {
  readonly id: string;
  readonly email: string;
  readonly plan: string;
  readonly updatedAt: string;
}

export interface CustomersInsert {
  readonly email: string;
  readonly plan: string;
  readonly updatedAt?: string;
}

export interface CustomersUpdate {
  readonly email?: string;
  readonly plan?: string;
  readonly updatedAt?: string;
}

export interface AuditLog {
  readonly id: string;
  readonly at: string;
  readonly txid: string;
  readonly actor: string | null;
  readonly tableName: string;
  readonly op: string;
  readonly rowId: string;
  readonly oldValues: jsonb<unknown> | null;
  readonly newValues: jsonb<unknown> | null;
}

export interface AuditLogInsert {
  readonly at?: string;
  readonly txid?: string;
  readonly actor?: string | null;
  readonly tableName: string;
  readonly op: string;
  readonly rowId: string;
  readonly oldValues?: jsonb<unknown> | null;
  readonly newValues?: jsonb<unknown> | null;
}

export interface AuditLogUpdate {
  readonly at?: string;
  readonly txid?: string;
  readonly actor?: string | null;
  readonly tableName?: string;
  readonly op?: string;
  readonly rowId?: string;
  readonly oldValues?: jsonb<unknown> | null;
  readonly newValues?: jsonb<unknown> | null;
}

export interface Rows {
  readonly customers: Customers;
  readonly audit_log: AuditLog;
}

export interface Inserts {
  readonly customers: CustomersInsert;
  readonly audit_log: AuditLogInsert;
}

export interface Updates {
  readonly customers: CustomersUpdate;
  readonly audit_log: AuditLogUpdate;
}
import type { ColumnFlags, ReferenceOptions } from "okmodel/pg";

declare module "okmodel/pg" {
  interface ColumnBuilder<TValue, TFlags extends ColumnFlags> {
    references(
      table: "customers" | "audit_log",
      options?: ReferenceOptions,
    ): ColumnBuilder<TValue, TFlags>;
  }
}

export type TableName = "customers" | "audit_log";
