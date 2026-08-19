# PostgreSQL Audit & Hierarchy Lab

## Project Overview

This project simulates the work of a database engineer building a
secure, auditable, and scalable PostgreSQL system. It demonstrates
four core database engineering practices in a single working
project: trigger-based audit logging, hierarchical data modeling with
recursive queries, version-controlled schema migrations with Flyway,
and least-privilege access control using database roles.

## Objectives

- Implement automatic change tracking using PL/pgSQL triggers and a
  central `audit_log` table.
- Model tree-structured data (a product category hierarchy) using the
  adjacency-list pattern and query it with a recursive CTE.
- Manage schema changes through versioned Flyway migrations rather
  than manual, ad-hoc schema edits.
- Apply least-privilege security by separating read-only and
  read-write access into distinct database roles.

## Repository Structure

postgres-audit-hierarchy-lab/
├── migrations/
│ ├── V1__core_tables.sql # Core application tables
│ ├── V2__audit_log.sql # Audit table, function, trigger
│ └── V3__categories.sql # Categories table + sample data
│
├── audit/
│ ├── audit_trigger.sql # Audit log table, function, trigger
│ ├── audit_test.sql # Test operations + audit trail query
│ └── audit_results.md # Captured audit output & analysis
│
├── hierarchy/
│ ├── categories_table.sql # Self-referencing categories table
│ ├── category_tree_query.sql # Recursive CTE traversal query
│ └── hierarchy_results.md # Query output & explanation
│
├── security/
│ ├── roles_and_permissions.sql # app_read / app_write roles + grants
│ ├── user_creation.sql # api login user, member of app_write
│ └── security_notes.md # Least-privilege explanation
│
├── docs/
│ ├── migration_report.md # Flyway migrate/info output
│ ├── audit_design.md # Audit system design explanation
│ ├── hierarchy_design.md # Hierarchy design explanation
│ └── reflection.md # Reflection on the lab
│
└── README.md


## Migration Workflow

Schema changes are managed through versioned Flyway migrations rather
than manual edits, ensuring every change is ordered, repeatable, and
tracked:

```bash
flyway -url=jdbc:postgresql://localhost/bootcamp -user=postgres migrate
flyway info
```

- `V1__core_tables.sql` creates the core application tables.
- `V2__audit_log.sql` creates the audit table, function, and trigger.
- `V3__categories.sql` creates the categories table and sample
  hierarchy data.

See `docs/migration_report.md` for the actual migration output and an
explanation of why migrations are preferred over manual schema
changes.

## Audit Logging Workflow

1. `audit/audit_trigger.sql` creates the `audit_log` table, the
   `audit()` trigger function, and the `trg_audit` trigger.
2. `audit/audit_test.sql` performs sample `UPDATE` and `DELETE`
   operations against the `students` table and queries the resulting
   audit trail.
3. `audit/audit_results.md` documents the captured before/after
   values for each change.

See `docs/audit_design.md` for a full explanation of how the audit
system works and why it's implemented at the database (trigger)
level.

## Security Implementation Summary

Access control follows the principle of least privilege:

- `app_read` — a `NOLOGIN` group role granted `CONNECT`, schema
  `USAGE`, and `SELECT` on all tables.
- `app_write` — a `NOLOGIN` group role granted `CONNECT`, schema
  `USAGE`, and `SELECT`/`INSERT`/`UPDATE`/`DELETE` on all tables.
- `api` — a `LOGIN` user that holds no direct table grants; all of
  its privileges come from being a member of `app_write`.

This means the application never connects as the `postgres`
superuser, and privilege changes only need to be made in one place
(the group role) rather than on every individual account.

See `security/security_notes.md` for the full explanation of why this
matters.
