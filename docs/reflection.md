# Reflection

Working through this lab tied together several database engineering
practices that I'd only encountered separately before, and seeing them
work together in one project made each one click in a way isolated
exercises hadn't.

**Audit logging** was the part that most changed how I think about
data integrity. Before this lab, I thought of "tracking changes" as
something an application does — logging an event, writing to a log
file. Building the `audit_log` table and the `audit()` trigger showed
me that the database itself can guarantee a record of every change,
regardless of what application code touched it. Because the trigger
fires on the database side, there's no way to modify a tracked table
and accidentally skip the audit step — that reliability is something
application-level logging can never fully promise. Storing the before
and after state as JSONB was also a small but important lesson: it
meant the audit table didn't need a rigid, matching schema for every
table it might ever track.

**Recursive queries** were the most conceptually new material for me.
I'd used CTEs before but never a recursive one, and initially the
idea of a query "calling itself" felt abstract. Working through the
category hierarchy — writing the anchor query for root nodes, then
the recursive step joining `parent_id` back to `id` — made it much
more concrete. It also reframed how I think about tree-shaped data in
general: instead of writing separate queries for each level, one
query can traverse an arbitrarily deep structure.

**Versioned migrations** with Flyway reinforced something I'd
understood in theory but hadn't practiced: that schema changes need
the same discipline as application code changes. Running `flyway
migrate` and `flyway info` and seeing the migration history tracked
made it clear why teams rely on this instead of manually running ALTER
statements against production — every change is ordered, repeatable,
and auditable in its own right.

**Least-privilege security** was the most immediately practical part
of the lab for me. Setting up `app_read` and `app_write` as group
roles, then creating the `api` login user as a member of `app_write`
rather than granting it permissions directly, made the benefit obvious:
if I need to adjust what the application can do, I only have to change
it in one place.

If I had to pick the most useful topic, I'd choose **audit logging**.
It's the piece I can most easily see myself reaching for in future
projects — even outside a school assignment — because "what changed,
and who changed it" is a question that comes up constantly in real
systems, and having the database answer it automatically feels like a
genuinely durable skill.