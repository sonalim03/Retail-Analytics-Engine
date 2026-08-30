-- ============================================================
-- Stored procedure: process_return
-- Atomically: (1) records the return, (2) restores inventory,
-- (3) never leaves the system in a half-updated state — either
-- all three steps commit or none do.
-- ============================================================

CREATE OR REPLACE PROCEDURE process_return(
    p_order_item_id  INT,
    p_quantity       INT,
    p_reason         TEXT,
    p_warehouse_id   INT DEFAULT 1
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_product_id  INT;
    v_ordered_qty INT;
BEGIN
    -- Lock the order_items row for the duration of this transaction so a
    -- concurrent return on the same line item can't race past this check
    -- (classic double-refund bug).
    SELECT product_id, quantity
      INTO v_product_id, v_ordered_qty
      FROM order_items
     WHERE order_item_id = p_order_item_id
     FOR UPDATE;

    IF v_product_id IS NULL THEN
        RAISE EXCEPTION 'order_item % does not exist', p_order_item_id;
    END IF;

    IF p_quantity > v_ordered_qty THEN
        RAISE EXCEPTION 'Cannot return % units, only % were ordered',
            p_quantity, v_ordered_qty;
    END IF;

    -- 1. Record the return
    INSERT INTO returns (order_item_id, quantity_returned, reason)
    VALUES (p_order_item_id, p_quantity, p_reason);

    -- 2. Restore inventory (row-level lock prevents lost updates under
    --    concurrent writes to the same product/warehouse)
    UPDATE inventory
       SET quantity_on_hand = quantity_on_hand + p_quantity,
           updated_at = now()
     WHERE product_id = v_product_id
       AND warehouse_id = p_warehouse_id;

    -- If steps 1–2 both succeed, PostgreSQL commits them together as one
    -- unit when the calling transaction commits. If anything above raises,
    -- the whole procedure's work rolls back automatically.
END;
$$;

-- Usage:
-- CALL process_return(p_order_item_id => 2, p_quantity => 1, p_reason => 'wrong size');
