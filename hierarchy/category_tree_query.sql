-- ============================================
-- Recursive CTE: Full Category Hierarchy
-- ============================================

WITH RECURSIVE category_tree AS (
    -- Base case: top-level categories (no parent)
    SELECT
        category_id,
        name,
        parent_id,
        1 AS depth,
        name::TEXT AS path
    FROM categories
    WHERE parent_id IS NULL

    UNION ALL

    -- Recursive case: children of the previous level
    SELECT
        c.category_id,
        c.name,
        c.parent_id,
        ct.depth + 1,
        ct.path || ' > ' || c.name
    FROM categories c
    JOIN category_tree ct ON c.parent_id = ct.category_id
)
SELECT
    category_id,
    REPEAT('    ', depth - 1) || name AS hierarchy,
    depth,
    path
FROM category_tree
ORDER BY path;
