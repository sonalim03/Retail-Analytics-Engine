# Retail Analytics Engine — Advanced SQL Portfolio Project

A PostgreSQL project built to demonstrate senior-level SQL skills for job applications:
window functions, recursive CTEs, cohort retention analysis, stored procedures,
triggers, materialized views, JSONB queries, transaction isolation, and query
optimization (with before/after `EXPLAIN ANALYZE` proof).

## Why this project

Most "SQL portfolio" repos stop at SELECT/JOIN/GROUP BY. This one is built
around the queries that actually come up in real interviews and on the job:
cohort retention, running totals, category tree traversal, race-condition-safe
inventory updates, and index tuning with measured results.

## Domain

A fictional e-commerce company: customers, orders, order items, products,
inventory, payments, returns, reviews, and a product category tree.

## Folder structure

```
adv-sql-portfolio/
├── README.md
├── diagrams/
│   └── er_diagram.md          # Mermaid ER diagram
├── schema/
│   ├── 01_schema.sql          # Tables, constraints, JSONB column
│   ├── 02_seed_data.sql       # ~synthetic sample data
│   └── 03_indexes.sql         # Baseline + tuned indexes
├── queries/
│   ├── 01_basic/              # Warm-up: joins, aggregates, filters
│   ├── 02_intermediate/       # Subqueries, GROUP BY HAVING, JSONB
│   └── 03_advanced/
│       ├── window_functions.sql
│       ├── recursive_cte.sql
│       ├── cohort_retention.sql   # ⭐ the flagship query
│       └── pivoting.sql
├── procedures/
│   └── process_return.sql     # Atomic refund + inventory restore
├── triggers/
│   └── inventory_audit.sql    # Auto audit log on price/stock changes
├── views/
│   └── materialized_views.sql # Nightly sales dashboard rollup
└── performance/
    └── optimization_writeup.md # Slow query → EXPLAIN ANALYZE → fix → proof
```

## How to run it

1. Spin up a free Postgres instance (Supabase, Neon, or local `docker run postgres`).
2. Run in order:
   ```bash
   psql $DATABASE_URL -f schema/01_schema.sql
   psql $DATABASE_URL -f schema/02_seed_data.sql
   psql $DATABASE_URL -f schema/03_indexes.sql
   ```
3. Explore `queries/`, `procedures/`, `triggers/`, `views/` in any order.
4. Read `performance/optimization_writeup.md` for the tuning case study.

## Highlight: Cohort Retention Analysis

`queries/03_advanced/cohort_retention.sql` buckets customers by signup month
and tracks what percentage of each cohort placed an order in each subsequent
month — the single most commonly requested "advanced SQL" interview query.
It combines a CTE, `DATE_TRUNC` bucketing, a self-join, and percentage math
in one readable query.

## What to put in your job application / GitHub README

- Link this repo directly in your resume under a "Projects" section.
- Pin the `cohort_retention.sql` and `optimization_writeup.md` files —
  reviewers open these first.
- Record a 3–5 min screen recording walking through one hard query and why
  you wrote it that way. This matters more than the code itself.
- Deploy the schema on Supabase/Neon free tier and link the live DB (read-only
  credentials) so reviewers can run queries themselves.

## Skills demonstrated (map this to job descriptions)

| Skill | Where |
|---|---|
| Window functions (RANK, LAG/LEAD, running totals) | `window_functions.sql` |
| Recursive CTEs (category tree, org chart) | `recursive_cte.sql` |
| Cohort / retention analysis | `cohort_retention.sql` |
| Pivoting with CASE WHEN | `pivoting.sql` |
| Stored procedures, atomic transactions | `procedures/process_return.sql` |
| Triggers, audit logging | `triggers/inventory_audit.sql` |
| Materialized views | `views/materialized_views.sql` |
| JSONB semi-structured queries | `queries/02_intermediate/` |
| Index tuning, EXPLAIN ANALYZE | `performance/optimization_writeup.md` |
| Transaction isolation / race conditions | `procedures/process_return.sql` |
