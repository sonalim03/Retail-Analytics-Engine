-- ============================================================
-- Pivoting — monthly sales pivoted by category using CASE WHEN
-- (portable across Postgres/MySQL/SQL Server, unlike crosstab())
-- ============================================================

SELECT
    DATE_TRUNC('month', o.order_date)::date AS order_month,
    SUM(CASE WHEN cat.name = 'Smartphones' THEN oi.quantity * oi.unit_price ELSE 0 END) AS smartphones,
    SUM(CASE WHEN cat.name = 'Accessories' THEN oi.quantity * oi.unit_price ELSE 0 END) AS accessories,
    SUM(CASE WHEN cat.name = 'Furniture'   THEN oi.quantity * oi.unit_price ELSE 0 END) AS furniture,
    SUM(CASE WHEN cat.name IN ('Men''s Clothing','Women''s Clothing')
             THEN oi.quantity * oi.unit_price ELSE 0 END)                                AS apparel,
    SUM(oi.quantity * oi.unit_price) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p      ON p.product_id = oi.product_id
JOIN categories cat   ON cat.category_id = p.category_id
GROUP BY 1
ORDER BY 1;

-- Postgres-native alternative using the tablefunc extension:
-- CREATE EXTENSION IF NOT EXISTS tablefunc;
-- SELECT * FROM crosstab(
--   'SELECT order_month, category_name, revenue FROM monthly_category_sales ORDER BY 1,2',
--   'SELECT DISTINCT category_name FROM monthly_category_sales ORDER BY 1'
-- ) AS ct(order_month date, accessories numeric, apparel numeric, furniture numeric, smartphones numeric);
