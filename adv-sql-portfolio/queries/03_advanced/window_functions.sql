-- ============================================================
-- Window functions — running totals, ranking, LAG/LEAD churn signal
-- ============================================================

-- 1. Running total of revenue per customer over time
SELECT
    o.customer_id,
    o.order_id,
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS order_total,
    SUM(SUM(oi.quantity * oi.unit_price))
        OVER (PARTITION BY o.customer_id ORDER BY o.order_date
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.customer_id, o.order_id, o.order_date
ORDER BY o.customer_id, o.order_date;

-- 2. Rank customers by lifetime value (dense rank, ties share a rank)
SELECT
    customer_id,
    lifetime_value,
    DENSE_RANK() OVER (ORDER BY lifetime_value DESC) AS ltv_rank
FROM (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS lifetime_value
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY o.customer_id
) t;

-- 3. Days since a customer's previous order (LAG) — a simple churn-risk signal.
--    A large gap between orders is often used as a feature for churn models.
SELECT
    customer_id,
    order_id,
    order_date,
    LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date,
    order_date - LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS days_since_last_order
FROM orders
ORDER BY customer_id, order_date;

-- 4. Month-over-month revenue growth (%) using LAG
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month,
        SUM(oi.quantity * oi.unit_price)         AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY 1
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0)
    , 2) AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;
