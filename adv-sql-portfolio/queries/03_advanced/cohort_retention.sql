-- ============================================================
-- ⭐ FLAGSHIP QUERY: Cohort Retention Analysis
-- ============================================================
-- Buckets customers into monthly signup cohorts, then measures what
-- percentage of each cohort placed at least one order in each
-- subsequent "month N since signup". This is one of the most
-- frequently asked "advanced SQL" interview/take-home questions,
-- because it forces you to combine CTEs, date bucketing, a
-- self-referencing join, and ratio math in one query.
-- ============================================================

WITH cohorts AS (
    -- Each customer's cohort = the month they signed up
    SELECT
        customer_id,
        DATE_TRUNC('month', signup_date)::date AS cohort_month
    FROM customers
),
cohort_size AS (
    -- How many customers are in each cohort
    SELECT cohort_month, COUNT(*) AS num_customers
    FROM cohorts
    GROUP BY cohort_month
),
customer_orders AS (
    -- Every (customer, month_they_ordered) pair, deduplicated
    SELECT DISTINCT
        o.customer_id,
        DATE_TRUNC('month', o.order_date)::date AS order_month
    FROM orders o
),
cohort_activity AS (
    -- Join orders back to each customer's cohort, and compute
    -- "months since signup" (0 = signup month, 1 = next month, ...)
    SELECT
        c.cohort_month,
        co.customer_id,
        (DATE_PART('year', co.order_month)  - DATE_PART('year', c.cohort_month)) * 12
      + (DATE_PART('month', co.order_month) - DATE_PART('month', c.cohort_month)) AS month_number
    FROM cohorts c
    JOIN customer_orders co ON co.customer_id = c.customer_id
    WHERE co.order_month >= c.cohort_month
)
SELECT
    ca.cohort_month,
    cs.num_customers                                   AS cohort_size,
    ca.month_number,
    COUNT(DISTINCT ca.customer_id)                      AS active_customers,
    ROUND(
        100.0 * COUNT(DISTINCT ca.customer_id) / cs.num_customers
    , 1)                                                AS retention_pct
FROM cohort_activity ca
JOIN cohort_size cs ON cs.cohort_month = ca.cohort_month
GROUP BY ca.cohort_month, cs.num_customers, ca.month_number
ORDER BY ca.cohort_month, ca.month_number;

-- ------------------------------------------------------------
-- Optional: pivot the above into a classic retention matrix
-- (cohort_month down the side, month_number across the top)
-- ------------------------------------------------------------
-- WITH ... (same CTEs as above) ...
-- SELECT
--     cohort_month,
--     MAX(CASE WHEN month_number = 0 THEN retention_pct END) AS m0,
--     MAX(CASE WHEN month_number = 1 THEN retention_pct END) AS m1,
--     MAX(CASE WHEN month_number = 2 THEN retention_pct END) AS m2,
--     MAX(CASE WHEN month_number = 3 THEN retention_pct END) AS m3
-- FROM <the query above as a subquery>
-- GROUP BY cohort_month
-- ORDER BY cohort_month;
