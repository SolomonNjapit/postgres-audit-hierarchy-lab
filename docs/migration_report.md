# Migration Report

## Migration Files Created

- `migrations/V1__core_tables.sql` — creates `students` and `enrollments`
  tables, plus seed data for 3 students.
- `migrations/V2__audit_log.sql` — creates `audit_log`, the `audit()`
  trigger function, and `trg_audit` attached to `students`.
- `migrations/V3__categories.sql` — creates the self-referencing
  `categories` table and inserts the Electronics/Computers/Laptops/Phones
  sample hierarchy.

Migrations were run against a dedicated database, `bootcamp_migrations`,
kept separate from the `bootcamp` database used earlier in Parts A–D.
This mirrors how migrations are normally tested against a clean
environment before being applied anywhere with live data.

## Flyway Migrate Output

Successfully validated 3 migrations (execution time 00:00.041s)
Current version of schema "public": << Empty Schema >>
Migrating schema "public" to version "1 - core tables"
Migrating schema "public" to version "2 - audit log"
Migrating schema "public" to version "3 - categories"
Successfully applied 3 migrations to schema "public" (execution time 00:00.376s)


## Flyway Info Output

| Category  | Version | Description | Type | Installed On        | State   |
|-----------|---------|-------------|------|----------------------|---------|
| Versioned | 1       | core tables | SQL  | 2026-08-19 10:07:58 | Success |
| Versioned | 2       | audit log   | SQL  | 2026-08-19 10:07:59 | Success |
| Versioned | 3       | categories  | SQL  | 2026-08-19 10:07:59 | Success |

## Order of Execution

Migrations ran strictly in version order — 1, then 2, then 3 — because
Flyway sorts by the numeric prefix in each filename (`V1__`, `V2__`,
`V3__`) and enforces that lower versions are always applied before higher
ones. This ordering also matched the dependency chain: V2's trigger
depends on the `students` table created in V1, and V3 stands alone.

## Why Migrations Are Preferred Over Manually Changing Schemas

- **Repeatability** — every environment (a teammate's laptop, staging,
  production) ends up with an identical schema, because everyone runs
  the exact same numbered SQL files in the exact same order, instead of
  someone manually typing `ALTER TABLE` commands that might be slightly
  different each time.
- **History and auditability** — Flyway's `flyway_schema_history` table
  is a permanent, queryable record of exactly which changes were applied
  and when. Manual changes leave no such trail.
- **Safety** — Flyway validates that already-applied migrations haven't
  been edited (checksums), preventing the exact problem covered earlier
  in this lab: silently modifying a migration that's already run and
  causing environments to drift apart.
- **Team collaboration** — multiple developers can add new migrations
  independently without stepping on each other, since each new change is
  just the next numbered file rather than a shared, mutable schema state.
- **Rollback and review** — SQL migration files can be code-reviewed
  (via pull requests) and version-controlled in git just like application
  code, unlike ad hoc manual changes run directly against a database
