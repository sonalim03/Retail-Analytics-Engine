# ER Diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : "ordered as"
    PRODUCTS ||--o{ INVENTORY : "stocked as"
    PRODUCTS }o--|| CATEGORIES : "belongs to"
    CATEGORIES }o--o| CATEGORIES : "parent of"
    ORDERS ||--o{ PAYMENTS : "paid via"
    ORDERS ||--o{ RETURNS : "may have"
    CUSTOMERS ||--o{ REVIEWS : writes
    PRODUCTS ||--o{ REVIEWS : receives
    PRODUCTS ||--o{ PRODUCT_PRICE_HISTORY : "price changes"

    CUSTOMERS {
        int customer_id PK
        text full_name
        text email
        date signup_date
    }
    CATEGORIES {
        int category_id PK
        text name
        int parent_category_id FK
    }
    PRODUCTS {
        int product_id PK
        text name
        int category_id FK
        numeric current_price
        jsonb attributes
    }
    PRODUCT_PRICE_HISTORY {
        int price_id PK
        int product_id FK
        numeric price
        timestamptz effective_from
        timestamptz effective_to
    }
    INVENTORY {
        int product_id FK
        int warehouse_id
        int quantity_on_hand
        timestamptz updated_at
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        timestamptz order_date
        text status
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
    }
    PAYMENTS {
        int payment_id PK
        int order_id FK
        numeric amount
        text method
        timestamptz paid_at
    }
    RETURNS {
        int return_id PK
        int order_item_id FK
        int quantity_returned
        text reason
        timestamptz returned_at
    }
    REVIEWS {
        int review_id PK
        int customer_id FK
        int product_id FK
        int rating
        text body
    }
```

Notes:
- `CATEGORIES` is self-referencing (`parent_category_id`) — used by the recursive CTE.
- `PRODUCT_PRICE_HISTORY` is a slowly changing dimension (SCD Type 2 style) —
  `current_price` on `products` is denormalized for fast reads, history table
  keeps the audit trail.
- `attributes` on `products` is JSONB for semi-structured, category-specific
  fields (e.g., `{"color": "red", "size": "M"}`).
