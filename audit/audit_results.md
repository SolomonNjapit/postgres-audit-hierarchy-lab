# Audit Log Test Results

## Test Script
See `audit_test.sql` for the executed statements:
- `UPDATE students SET full_name = 'Kofi M.' WHERE student_id = 1;`
- `DELETE FROM students WHERE student_id = 3;`

Note: the lab template used `id` and `name` as column names. The actual
`students` table in this project uses `student_id` and `full_name`, so the
test script was adapted to match the real schema while preserving the same
logic (one UPDATE, one DELETE, then a query of the audit trail).

## Audit Log Output

| tbl      | op     | was          | now      | at                          |
|----------|--------|--------------|----------|-----------------------------|
| students | DELETE | Tariq Diallo |          | 2026-08-19 09:51:34.927827+03 |
| students | UPDATE | Kofi Mensah  | Kofi M.  | 2026-08-19 09:51:34.895264+03 |

## Changes Captured

1. **UPDATE** — student_id 1's `full_name` changed from "Kofi Mensah" to
   "Kofi M.". Both the old and new row values were captured in JSONB
   (`old_row` and `new_row`), timestamped automatically via the trigger.
2. **DELETE** — student_id 3 (Tariq Diallo) was removed from `students`.
   The full row was preserved in `old_row` before deletion, with `new_row`
   left NULL since no row exists after a delete.

## Differences Between Old and New Values

- The UPDATE row shows both `was` and `now` populated, letting us see the
  exact before/after value for the changed column.
- The DELETE row shows only `was` populated and `now` empty, since a
  deleted row has no "after" state — the entire OLD row is preserved for
  recovery/audit purposes even though the live row is gone.
- Both changes were correctly attributed to the `postgres` user
  (`changed_by`, captured via `current_user` inside the trigger function)
  and timestamped to the millisecond via `now()`.

## Screenshot

![Audit log test output](audit_test_output.png)
