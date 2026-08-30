-- ============================================================
-- Materialized view: nightly-refreshed sales dashboard rollup.
-- Dashboards hit this instead of re-aggregating raw order data
-- on every page load.
-- ============================================================

CREATE MATERIALIZED VIEW mv_daily_sales_summary AS
SELECT
    DATE_TRUNC('day', o.order_date)::date AS sale_date,
    cat.name                              AS category_name,
    COUNT(DISTINCT o.order_id)            AS num_orders,
    SUM(oi.quantity)                      AS units_sold,
    SUM(oi.quantity * oi.unit_price)      AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p      ON p.product_id = oi.product_id
JOIN categories cat   ON cat.category_id = p.category_id
WHERE o.status = 'completed'
GROUP BY 1, 2
WITH NO DATA;   -- populate explicitly on first deploy, see below

-- Unique index required for CONCURRENTLY refresh (no long read-locks)
CREATE UNIQUE INDEX idx_mv_daily_sales_summary
    ON mv_daily_sales_summary (sale_date, category_name);

-- First population
REFRESH MATERIALIZED VIEW mv_daily_sales_summary;

-- Nightly refresh job (schedule via pg_cron, cron + psql, or your
-- orchestrator of choice). CONCURRENTLY keeps the view queryable
-- while it refreshes.
-- Example pg_cron entry:
-- SELECT cron.schedule(
--   'refresh_daily_sales_summary',
--   '0 2 * * *',   -- 2 AM daily
--   $$REFRESH MATERIALIZED VIEW CONCURRENTLY mv_daily_sales_summary$$
-- );
