-- Two inventory triggers for prescription item inserts.
CREATE OR REPLACE FUNCTION clinic_check_prescription_stock() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE available_stock INTEGER;
BEGIN
    SELECT stock_quantity INTO available_stock
    FROM medicine WHERE medicine_id = NEW.medicine_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Medicine % does not exist', NEW.medicine_id;
    END IF;
    IF available_stock < NEW.quantity THEN
        RAISE EXCEPTION 'Insufficient stock for medicine %: available %, requested %',
            NEW.medicine_id, available_stock, NEW.quantity;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION clinic_decrement_prescription_stock() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE medicine SET stock_quantity = stock_quantity - NEW.quantity
    WHERE medicine_id = NEW.medicine_id;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_check_prescription_stock ON prescription_item;
CREATE TRIGGER trg_check_prescription_stock
BEFORE INSERT ON prescription_item
FOR EACH ROW EXECUTE FUNCTION clinic_check_prescription_stock();

DROP TRIGGER IF EXISTS trg_decrement_prescription_stock ON prescription_item;
CREATE TRIGGER trg_decrement_prescription_stock
AFTER INSERT ON prescription_item
FOR EACH ROW EXECUTE FUNCTION clinic_decrement_prescription_stock();
