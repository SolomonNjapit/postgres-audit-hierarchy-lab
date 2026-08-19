# Hierarchy Design

## Adjacency-List Hierarchy Design

The category hierarchy uses the **adjacency-list model**, one of the
simplest ways to represent tree-structured data in a relational
database. Each row in the `categories` table represents one node in
the tree, and stores a single pointer to its immediate parent. There
is no separate table for the tree structure — the hierarchy is
encoded entirely within the `categories` table itself, using a
`parent_id` column that references another row's `id` in the same
table.

For example, in the lab's sample data:

Electronics
├── Computers
│ └── Laptops
└── Phones


- `Electronics` has `parent_id = NULL` (it's a root node)
- `Computers` has `parent_id` pointing to `Electronics`'s `id`
- `Laptops` has `parent_id` pointing to `Computers`'s `id`
- `Phones` has `parent_id` pointing to `Electronics`'s `id`

## Self-Referencing Foreign Keys

The `parent_id` column is a **self-referencing foreign key** — it
references the primary key of the *same* table (`categories.id`)
rather than a different one. This is what makes the adjacency-list
model work: instead of needing a separate "tree" table describing
relationships, each row simply says "I belong under this other row in
this same table."

This design has clear trade-offs:

- **Pros:** simple schema, easy to insert/move/delete a single node
  (just update its `parent_id`), and it enforces referential
  integrity — a category can't point to a parent that doesn't exist.
- **Cons:** retrieving an entire subtree or the full hierarchy
  requires either multiple queries (one per level) or a recursive
  query, since a single flat `SELECT` only shows one level of
  parent/child relationships at a time.

## Recursive CTE Traversal

To read the *entire* tree in one query, we use a **recursive Common
Table Expression** (`WITH RECURSIVE`). A recursive CTE has two parts:

1. **Base case (anchor query):** selects the starting point of the
   traversal — typically the root nodes, where `parent_id IS NULL`.
2. **Recursive case:** joins the CTE back to itself, matching each
   row's `id` to another row's `parent_id`, which pulls in the next
   level down. Postgres repeats this step automatically, going one
   level deeper each time, until no more matching child rows are
   found.

The two parts are combined with `UNION ALL`, so the final result set
contains every node at every depth, without knowing in advance how
many levels the tree has. This is what makes recursive CTEs powerful
for tree structures: the same query works whether the hierarchy is 3
levels deep or 30, since the recursion naturally stops once it runs
out of children to find.

A common addition is tracking depth (incrementing a counter at each
recursive step) so the output can be indented or sorted to visually
reflect the tree structure, rather than returning rows in an
arbitrary order.