# Category Hierarchy Results

## Query Used
See `category_tree_query.sql`. It uses a recursive CTE with two parts:

1. **Base case** — selects all top-level categories (`parent_id IS NULL`),
   starting them at `depth = 1` with `path` set to just their own name.
2. **Recursive case** — joins `categories` back to the CTE itself
   (`category_tree`) on `c.parent_id = ct.category_id`, pulling in each
   child row, incrementing `depth` by 1, and appending the child's name
   onto the parent's `path` with a `>` separator.

The two parts are combined with `UNION ALL`, and PostgreSQL repeats the
recursive step until no more matching child rows are found (i.e. until it
reaches the leaves of the tree — categories with no children of their
own).

## Hierarchy Output

| category_id | hierarchy         | depth | path                          |
|-------------|-------------------|-------|-------------------------------|
| 1           | Electronics       | 1     | Electronics                   |
| 2           |     Computers     | 2     | Electronics > Computers       |
| 4           |         Laptops   | 3     | Electronics > Computers > Laptops |
| 3           |     Phones        | 2     | Electronics > Phones          |

Visually:

Electronics
├── Computers
│ └── Laptops
└── Phones


## How Recursive CTEs Work

A recursive CTE (`WITH RECURSIVE`) lets you query hierarchical or
tree-shaped data of unknown depth — something a normal single-pass query
can't do, since you don't know in advance how many levels of parent/child
relationships exist.

It works in two logical steps:

1. **Anchor/base query** runs once and produces the starting rows (here,
   categories with no parent).
2. **Recursive query** runs repeatedly, each time joining against the
   *result of the previous iteration* (not the original table) to find
   the next level down. Every pass adds one more level of depth.

PostgreSQL keeps executing the recursive step and unioning the results
together until a pass returns zero new rows — at that point there are no
more children to find, and the recursion stops automatically. This is
what makes the pattern safe for trees of arbitrary depth, rather than
having to hardcode a fixed number of JOINs for each level.

This is the same adjacency-list technique used for things like
`categories` → subcategories, comment threads with replies, or org charts
with reporting structures.

## Screenshot

![Category tree query output](category_tree_output.png)
