# Security Notes: Least-Privilege Access Control

## What Least Privilege Means

Least privilege means every account — human or application — should
only have the exact permissions it needs to do its job, and nothing
more. In this lab, the `api` user can read and write application
data (`SELECT`, `INSERT`, `UPDATE`, `DELETE`), but it cannot create
or drop tables, alter schemas, manage roles, or perform any
administrative action. If `api`'s credentials were ever compromised,
the damage an attacker could do is limited to the data the
application is already allowed to touch — not the entire database
cluster.

## Why Applications Should Not Use Superuser Accounts

The `postgres` superuser bypasses all permission checks, including
row-level security. If an application connected as `postgres`:

- A SQL injection vulnerability could let an attacker drop tables,
  read every row in the database, or even manage other roles.
- A bug in the application code (an unbounded `DELETE`, a
  mistakenly broad `UPDATE`) could destroy or corrupt data with
  nothing to stop it.
- There would be no way to reason about what the application *should*
  be able to do versus what it merely *can* do.

Using a scoped role like `api` (member of `app_write`) means the
database itself enforces a ceiling on what the application can do,
independent of the application code's correctness.

## Differences Between `app_read` and `app_write`

| Role | Privileges | Typical use |
|---|---|---|
| `app_read` | `CONNECT`, `USAGE` on schema, `SELECT` on tables | Reporting tools, dashboards, read replicas, analytics queries — anything that only needs to view data |
| `app_write` | `CONNECT`, `USAGE` on schema, `SELECT`/`INSERT`/`UPDATE`/`DELETE` on tables, `USAGE` on sequences | The main application backend, which needs to create and modify records in addition to reading them |

Both roles are `NOLOGIN` group roles — nobody connects to Postgres
*as* `app_read` or `app_write` directly. Instead, actual login users
(like `api`) are granted membership in the appropriate group. This
means privilege changes only ever need to happen in one place (the
group role), and every member automatically inherits the update —
rather than having to re-grant permissions on every individual user
account.

## How `api` Fits In

The `api` user is a `LOGIN` role granted membership in `app_write`.
It holds no direct table grants of its own — every privilege it has
comes from `app_write` membership. This keeps the permission model
simple to audit: to see what `api` can do, you only need to look at
what `app_write` can do.