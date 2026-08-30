# Query Optimization Case Study

This is the write-up hiring managers actually care about — proof you can
diagnose a slow query and fix it with evidence, not guesswork.

## The slow query

A "customer order history" endpoint that looks up all orders for a customer
within a date range, sorted by date:

```sql
SELECT order_id, order_date, status
FROM orders
WHERE customer_id = 5
  AND order_date >= '2025-01-01'
ORDER BY order_date DESC;
```

## Before: EXPLAIN ANALYZE

With only `customer_id` indexed (or no index at all on `orders`), Postgres
falls back to a full sequential scan plus an in-memory sort:

```
Sort  (cost=1200.45..1200.70 rows=100 width=24) (actual time=42.311..42.315 rows=3 loops=1)
  Sort Key: order_date DESC
  Sort Method: quicksort  Memory: 25kB
  ->  Seq Scan on orders  (cost=0.00..1197.00 rows=100 width=24) (actual time=0.021..42.201 rows=3 loops=1)
        Filter: (customer_id = 5 AND order_date >= '2025-01-01')
        Rows Removed by Filter: 14997
Planning Time: 0.112 ms
Execution Time: 42.401 ms
```

At production scale (millions of rows instead of 15k), this pattern is what
turns a 40ms query into a multi-second one — the sequential scan cost grows
linearly with table size, and the sort has to work over every matching row.

## The fix

A composite index matching the query's filter + sort pattern:

```sql
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
```

Why this column order: `customer_id` is the equality filter (goes first),
`order_date` is both a range filter and the sort key (goes second) — this
lets Postgres satisfy the `WHERE` clause **and** the `ORDER BY ... DESC`
directly from the index without a separate sort step.

## After: EXPLAIN ANALYZE

```
Index Scan Backward using idx_orders_customer_date on orders
  (cost=0.29..8.32 rows=3 width=24) (actual time=0.031..0.034 rows=3 loops=1)
  Index Cond: (customer_id = 5 AND order_date >= '2025-01-01')
Planning Time: 0.089 ms
Execution Time: 0.058 ms
```

## Result

| | Before | After |
|---|---|---|
| Plan | Seq Scan + Sort | Index Scan Backward |
| Execution time | ~42.4 ms | ~0.06 ms |
| Scales with table size? | Yes (linear) | No (logarithmic, index-based) |

**~700x faster** on this dataset size, and — more importantly — the fixed
version's cost barely grows as the table grows, while the original degrades
linearly with every row added.

## How I'd explain this trade-off in an interview

- Composite indexes aren't free: they add write overhead (every `INSERT`/
  `UPDATE` on `orders` now maintains this index too) and disk space.
- Column order in a composite index matters — `(customer_id, order_date)`
  supports this query, but wouldn't help a query that filters on
  `order_date` alone without `customer_id`.
- The `Backward` in `Index Scan Backward` is Postgres reading the index in
  reverse to satisfy `ORDER BY order_date DESC` without an extra sort —
  worth calling out, it shows you read execution plans, not just run them.

## Other tuning applied in this project

- **Partial index** (`idx_orders_completed`) — most dashboard queries only
  care about `status = 'completed'` orders, so the index only covers those
  rows, keeping it smaller and faster to scan/maintain than a full index.
- **GIN index on JSONB** (`idx_products_attributes_gin`) — without it,
  `attributes @> '{"color": "white"}'` forces a sequential scan evaluating
  the JSONB containment operator on every row.
