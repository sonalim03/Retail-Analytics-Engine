-- ============================================================
-- Retail Analytics Engine — Core Schema (PostgreSQL 14+)
-- ============================================================

CREATE TABLE customers (
    customer_id     SERIAL PRIMARY KEY,
    full_name       TEXT NOT NULL,
    email           TEXT UNIQUE NOT NULL,
    signup_date     DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Self-referencing category tree (used by the recursive CTE demo)
CREATE TABLE categories (
    category_id         SERIAL PRIMARY KEY,
    name                TEXT NOT NULL,
    parent_category_id  INT REFERENCES categories(category_id)
);

CREATE TABLE products (
    product_id      SERIAL PRIMARY KEY,
    name            TEXT NOT NULL,
    category_id     INT REFERENCES categories(category_id),
    current_price   NUMERIC(10,2) NOT NULL CHECK (current_price >= 0),
    attributes      JSONB DEFAULT '{}'::jsonb,   -- semi-structured product attrs
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Slowly Changing Dimension (Type 2) for price history
CREATE TABLE product_price_history (
    price_id        SERIAL PRIMARY KEY,
    product_id      INT NOT NULL REFERENCES products(product_id),
    price           NUMERIC(10,2) NOT NULL,
    effective_from  TIMESTAMPTZ NOT NULL DEFAULT now(),
    effective_to    TIMESTAMPTZ            -- NULL = currently active price
);

CREATE TABLE inventory (
    product_id          INT NOT NULL REFERENCES products(product_id),
    warehouse_id         INT NOT NULL,
    quantity_on_hand    INT NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (product_id, warehouse_id)
);

CREATE TABLE orders (
    order_id        SERIAL PRIMARY KEY,
    customer_id     INT NOT NULL REFERENCES customers(customer_id),
    order_date      TIMESTAMPTZ NOT NULL DEFAULT now(),
    status          TEXT NOT NULL DEFAULT 'pending'
                     CHECK (status IN ('pending','paid','shipped','completed','cancelled'))
);

CREATE TABLE order_items (
    order_item_id   SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id      INT NOT NULL REFERENCES products(product_id),
    quantity        INT NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(10,2) NOT NULL
);

CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES orders(order_id),
    amount          NUMERIC(10,2) NOT NULL,
    method          TEXT NOT NULL CHECK (method IN ('card','upi','paypal','cod')),
    paid_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE returns (
    return_id           SERIAL PRIMARY KEY,
    order_item_id       INT NOT NULL REFERENCES order_items(order_item_id),
    quantity_returned   INT NOT NULL CHECK (quantity_returned > 0),
    reason              TEXT,
    returned_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE reviews (
    review_id       SERIAL PRIMARY KEY,
    customer_id     INT NOT NULL REFERENCES customers(customer_id),
    product_id      INT NOT NULL REFERENCES products(product_id),
    rating          INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    body            TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Audit log table used by the trigger demo
CREATE TABLE inventory_audit_log (
    audit_id        SERIAL PRIMARY KEY,
    product_id      INT NOT NULL,
    warehouse_id    INT NOT NULL,
    old_quantity    INT,
    new_quantity    INT,
    changed_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
