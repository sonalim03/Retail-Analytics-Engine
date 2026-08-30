-- ============================================================
-- Trigger: auto-log every inventory quantity change to
-- inventory_audit_log. Demonstrates trigger functions + audit
-- logging, a common real-world compliance requirement.
-- ============================================================

CREATE OR REPLACE FUNCTION log_inventory_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF (TG_OP = 'UPDATE' AND OLD.quantity_on_hand IS DISTINCT FROM NEW.quantity_on_hand)
       OR TG_OP = 'INSERT' THEN
        INSERT INTO inventory_audit_log (
            product_id, warehouse_id, old_quantity, new_quantity
        ) VALUES (
            NEW.product_id,
            NEW.warehouse_id,
            CASE WHEN TG_OP = 'UPDATE' THEN OLD.quantity_on_hand ELSE NULL END,
            NEW.quantity_on_hand
        );
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_inventory_audit
AFTER INSERT OR UPDATE ON inventory
FOR EACH ROW
EXECUTE FUNCTION log_inventory_change();

-- ------------------------------------------------------------
-- Second trigger: auto-close the previous price_history row and
-- open a new one whenever a product's current_price changes —
-- keeps the SCD Type 2 table consistent without app-layer code.
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION track_price_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.current_price IS DISTINCT FROM OLD.current_price THEN
        UPDATE product_price_history
           SET effective_to = now()
         WHERE product_id = NEW.product_id
           AND effective_to IS NULL;

        INSERT INTO product_price_history (product_id, price, effective_from)
        VALUES (NEW.product_id, NEW.current_price, now());
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_track_price_change
AFTER UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION track_price_change();
