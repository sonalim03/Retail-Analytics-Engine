-- ============================================================
-- Basic tier: joins, aggregates, filtering
-- ============================================================

-- 1. Total revenue and order count per customer
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id)                 AS total_orders,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
FROM customers c
LEFT JOIN orders o       ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC;

-- 2. Products never ordered (LEFT JOIN + IS NULL, classic anti-join)
SELECT p.product_id, p.name
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;

-- 3. Average rating per product, only products with >= 1 review
SELECT
    p.name,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    COUNT(r.review_id)      AS review_count
FROM products p
JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.name
HAVING COUNT(r.review_id) >= 1
ORDER BY avg_rating DESC;
