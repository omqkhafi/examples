import { fn, trigger, triggerType } from "okmodel/fn";
import { index, schema, sql, table, t } from "okmodel/pg";

export const customers = table("customers", {
  id: t.identity(),
  email: t.text().unique(),
  plan: t.text(),
  updatedAt: t.timestamptz().defaultNow(),
});

export const auditLog = table("audit_log", {
  id: t.identity(),
  at: t.timestamptz().defaultNow(),
  txid: t.bigint().default(sql`pg_current_xact_id()::text::bigint`),
  actor: t.text().nullable().default(sql`nullif(current_setting('app.user_id', true), '')`),
  tableName: t.text(),
  op: t.text(),
  rowId: t.text(),
  oldValues: t.jsonb().nullable(),
  newValues: t.jsonb().nullable(),
}, {
  indexes: (c) => [index(c.tableName, c.rowId, c.id)],
});

// The same function body as sql/audit.sql.
const auditRow = fn("audit_row", {
  returns: triggerType,
  language: "plpgsql",
  body: sql`
declare
  o jsonb := case when tg_op <> 'INSERT' then to_jsonb(old) - 'updated_at' end;
  n jsonb := case when tg_op <> 'DELETE' then to_jsonb(new) - 'updated_at' end;
  rid text := coalesce(n ->> 'id', o ->> 'id');
begin
  if tg_op = 'UPDATE' then
    select jsonb_object_agg(e.key, o -> e.key), jsonb_object_agg(e.key, e.value)
      into o, n
      from jsonb_each(to_jsonb(new) - 'updated_at') as e
     where e.value is distinct from (to_jsonb(old) -> e.key);
    if n is null then
      return null;
    end if;
  end if;
  insert into audit_log (table_name, op, row_id, old_values, new_values)
  values (tg_table_name, lower(tg_op), rid, o, n);
  return null;
end`,
  dependsOn: [auditLog],
});

export const app = schema({
  casing: "snake",
  tables: [customers, auditLog],
  functions: [auditRow],
  triggers: [
    trigger("customers_audit", {
      on: customers,
      timing: "after",
      events: ["insert", "update", "delete"],
      level: "row",
      calls: auditRow,
    }),
  ],
});
