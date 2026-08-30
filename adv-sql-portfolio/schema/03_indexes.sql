-- ============================================================
-- Baseline + tuned indexes.
-- See performance/optimization_writeup.md for the before/after
-- EXPLAIN ANALYZE story behind these choices.
-- ============================================================

-- Foreign key lookups (Postgres does NOT auto-index FKs)
CREATE INDEX idx_orders_customer_id       ON orders(customer_id);
CREATE INDEX idx_order_items_order_id     ON order_items(order_id);
CREATE INDEX idx_order_items_product_id   ON order_items(product_id);
CREATE INDEX idx_payments_order_id        ON payments(order_id);
CREATE INDEX idx_reviews_product_id       ON reviews(product_id);
CREATE INDEX idx_products_category_id     ON products(category_id);

-- Composite index tuned for the "orders by customer within a date range"
-- query pattern used heavily by cohort/retention and RFM queries.
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);

-- Partial index: most dashboards only ever query completed orders
CREATE INDEX idx_orders_completed ON orders(order_date)
    WHERE status = 'completed';

-- GIN index to make JSONB attribute lookups on products fast
CREATE INDEX idx_products_attributes_gin ON products USING GIN (attributes);

-- Speeds up "current active price" lookups on the SCD table
CREATE INDEX idx_price_history_active ON product_price_history(product_id)
    WHERE effective_to IS NULL;
