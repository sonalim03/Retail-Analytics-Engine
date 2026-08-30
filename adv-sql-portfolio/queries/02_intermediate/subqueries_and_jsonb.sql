-- ============================================================
-- Intermediate tier: correlated subqueries, HAVING, JSONB queries
-- ============================================================

-- 1. Customers whose spend is above the overall average spend
--    (correlated subquery pattern)
SELECT c.customer_id, c.full_name, t.total_spent
FROM customers c
JOIN (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY o.customer_id
) t ON t.customer_id = c.customer_id
WHERE t.total_spent > (
    SELECT AVG(sub.customer_total)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS customer_total
        FROM orders o2
        JOIN order_items oi2 ON oi2.order_id = o2.order_id
        GROUP BY o2.customer_id
    ) sub
);

-- 2. Products filtered by a JSONB attribute (needs the GIN index)
SELECT product_id, name, attributes
FROM products
WHERE attributes @> '{"color": "white"}';

-- 3. Extract a specific JSONB field and use it in a WHERE clause
SELECT name, (attributes ->> 'storage_gb')::int AS storage_gb
FROM products
WHERE (attributes ->> 'storage_gb')::int >= 128;

-- 4. Monthly order count with HAVING (only months with 2+ orders)
SELECT
    DATE_TRUNC('month', order_date)::date AS order_month,
    COUNT(*) AS order_count
FROM orders
GROUP BY 1
HAVING COUNT(*) >= 2
ORDER BY 1;
