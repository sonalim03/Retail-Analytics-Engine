-- ============================================================
-- Recursive CTE — category tree traversal
-- ============================================================

-- 1. Full category tree with depth level and breadcrumb path
WITH RECURSIVE category_tree AS (
    -- anchor: top-level categories
    SELECT
        category_id,
        name,
        parent_category_id,
        0 AS depth,
        name::text AS path
    FROM categories
    WHERE parent_category_id IS NULL

    UNION ALL

    -- recursive step: children of the previous level
    SELECT
        c.category_id,
        c.name,
        c.parent_category_id,
        ct.depth + 1,
        ct.path || ' > ' || c.name
    FROM categories c
    JOIN category_tree ct ON c.parent_category_id = ct.category_id
)
SELECT category_id, depth, path
FROM category_tree
ORDER BY path;

-- 2. Given a leaf category, roll up total product count for it AND
--    all its ancestor categories (useful for a category sidebar with counts)
WITH RECURSIVE ancestors AS (
    SELECT category_id, parent_category_id
    FROM categories
    WHERE category_id = 3   -- start at 'Smartphones'

    UNION ALL

    SELECT c.category_id, c.parent_category_id
    FROM categories c
    JOIN ancestors a ON c.category_id = a.parent_category_id
)
SELECT a.category_id, cat.name, COUNT(p.product_id) AS product_count
FROM ancestors a
JOIN categories cat ON cat.category_id = a.category_id
LEFT JOIN products p ON p.category_id = cat.category_id
GROUP BY a.category_id, cat.name
ORDER BY a.category_id;
