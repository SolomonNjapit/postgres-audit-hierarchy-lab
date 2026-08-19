# Audit Log Design

## How the Audit Log Works

The audit system is built around three pieces working together:

1. **`audit_log` table** — a single central table that stores a record
   of every tracked change, regardless of which table it happened on.
   Each row captures the table name, the operation performed
   (`INSERT`, `UPDATE`, or `DELETE`), the row's values before and
   after the change, who made the change, and when.

2. **`audit()` trigger function** — a PL/pgSQL function that runs
   automatically whenever a tracked table is modified. It inspects
   the special `OLD` and `NEW` row variables that Postgres provides
   inside triggers, converts them to JSONB, and inserts a new row
   into `audit_log` describing what happened. It uses `TG_TABLE_NAME`
   and `TG_OP` (built-in trigger variables) so the same function can
   serve multiple tables without being rewritten for each one.

3. **`trg_audit` trigger** — attached to the tables we want to track
   (e.g. `students`). It's defined as an `AFTER INSERT OR UPDATE OR
   DELETE` trigger, so it fires only after Postgres has confirmed the
   change succeeded, and calls the `audit()` function for each
   affected row.

Together, this means any change to a tracked table is automatically
and reliably logged, without the application code needing to
remember to log anything itself.

## Why Triggers Are Useful

Triggers move auditing responsibility out of the application layer
and into the database itself. This matters because:

- **Nothing can bypass it.** Whether a change comes from the
  application, a script, or someone running `psql` directly, the
  trigger fires the same way. Application-level logging can be
  skipped by mistake or bypassed entirely by a direct database
  connection — a trigger cannot.
- **One place to maintain.** The logging logic lives in one function,
  not scattered across every place in the application that might
  modify data.
- **Atomic with the change.** The audit entry is written in the same
  transaction as the data change. If the transaction rolls back, the
  audit entry rolls back with it — there's no risk of an audit log
  entry existing for a change that never actually happened.

## Advantages of Storing Changes as JSONB

The audit log stores `old_row` and `new_row` as `JSONB` rather than as
separate typed columns for every possible field. This has several
benefits:

- **Table-agnostic.** A single `audit_log` table can track any table
  in the database, regardless of how many columns it has or what
  they're called, because the entire row is captured as one JSONB
  document rather than needing a matching column for every tracked
  field.
- **Schema flexibility.** If a tracked table gains or loses a column,
  the audit table doesn't need to be altered — it simply stores
  whatever shape the row happened to be at that moment.
- **Queryable.** JSONB isn't just a blob of text — Postgres can index
  and query into it directly (e.g. `old_row->>'name'`), so we can
  still compare specific field values before and after a change
  without needing a rigid schema.
- **Compact history.** Storing the full before/after row (rather than
  just the changed columns) makes it trivial to reconstruct exactly
  what a row looked like at any point in its history, and to diff
  any field, not just the ones we anticipated caring about.