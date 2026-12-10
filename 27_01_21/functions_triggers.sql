-- Funkcje i triggery - PostgreSQL
-- Zgodne z nowa struktura (movements: borrow/return/transfer/add/remove)

-- Blokada edycji/usuwania historii operacji
CREATE OR REPLACE FUNCTION prevent_movements_mutation()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'Tabela movements jest niemodyfikowalna (audit log)';
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_movements_no_update ON movements;
CREATE TRIGGER trg_movements_no_update
BEFORE UPDATE OR DELETE ON movements
FOR EACH ROW EXECUTE FUNCTION prevent_movements_mutation();

-- Ustawianie dat dla order_items na podstawie statusu
CREATE OR REPLACE FUNCTION set_order_timestamps()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'cart' THEN
        NEW.ordered_at := NULL;
        NEW.received_at := NULL;
    ELSIF NEW.status = 'ordered' THEN
        IF NEW.ordered_at IS NULL THEN NEW.ordered_at := NOW(); END IF;
        NEW.received_at := NULL;
    ELSIF NEW.status = 'received' THEN
        IF NEW.ordered_at IS NULL THEN NEW.ordered_at := NOW(); END IF;
        IF NEW.received_at IS NULL THEN NEW.received_at := NOW(); END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_order_timestamps ON order_items;
CREATE TRIGGER trg_order_timestamps
BEFORE INSERT OR UPDATE OF status ON order_items
FOR EACH ROW EXECUTE FUNCTION set_order_timestamps();

-- Funkcja pomocnicza: aktualizacja/utworzenie pozycji w stock
CREATE OR REPLACE FUNCTION apply_stock_delta(
    p_component_id INT, p_owner_id INT, p_location TEXT, p_delta INT
) RETURNS VOID AS $$
DECLARE
    v_id INT;
    v_qty INT;
BEGIN
    SELECT id, qty INTO v_id, v_qty
    FROM stock
    WHERE component_id = p_component_id AND owner_id = p_owner_id
      AND COALESCE(location, '') = COALESCE(p_location, '')
    FOR UPDATE;

    IF v_id IS NULL THEN
        IF p_delta < 0 THEN
            RAISE EXCEPTION 'Brak pozycji w stock do zmniejszenia';
        END IF;
        INSERT INTO stock(component_id, owner_id, location, qty)
        VALUES (p_component_id, p_owner_id, p_location, p_delta);
    ELSE
        IF v_qty + p_delta < 0 THEN
            RAISE EXCEPTION 'Niewystarczajaca ilosc w stock';
        END IF;
        UPDATE stock SET qty = v_qty + p_delta WHERE id = v_id;
        DELETE FROM stock WHERE id = v_id AND qty = 0;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Aplikowanie ruchu magazynowego do stock
-- Uproszczony model: add zwieksza stock wlasciciela/holdera, remove zmniejsza,
-- borrow/return/transfer rejestruja ruch; aktualizacja stock dotyczy owner_id+location.
CREATE OR REPLACE FUNCTION apply_movement()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.kind = 'add' THEN
        PERFORM apply_stock_delta(NEW.component_id, NEW.holder_id, NEW.location, NEW.qty);
    ELSIF NEW.kind = 'remove' THEN
        PERFORM apply_stock_delta(NEW.component_id, NEW.holder_id, NEW.location, -NEW.qty);
    ELSIF NEW.kind = 'borrow' THEN
        PERFORM apply_stock_delta(NEW.component_id, NEW.holder_id, NEW.location, -NEW.qty);
    ELSIF NEW.kind = 'return' THEN
        PERFORM apply_stock_delta(NEW.component_id, NEW.holder_id, NEW.location, NEW.qty);
    ELSIF NEW.kind = 'transfer' THEN
        -- transfer: log ruchu; korekta stock wykonywana przez osobne ruchy add/remove w modelu prostym
        NULL;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_apply_movement ON movements;
CREATE TRIGGER trg_apply_movement
AFTER INSERT ON movements
FOR EACH ROW EXECUTE FUNCTION apply_movement();
