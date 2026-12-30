-- PostgreSQL Functions

-- Function 1: Get Patient Appointment Count, Returns the total number of appointments for a patient.
CREATE OR REPLACE FUNCTION get_patient_appointment_count(p_patient_id INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    appointment_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO appointment_count
    FROM appointment
    WHERE patient_id = p_patient_id;

    RETURN appointment_count;
END;
$$;


-- Function 2: Get Medicine Stock Status, Returns the current stock status of a medicine.
CREATE OR REPLACE FUNCTION get_medicine_stock_status(p_medicine_id INTEGER)
RETURNS VARCHAR(30)
LANGUAGE plpgsql
AS $$
DECLARE
    stock_status VARCHAR(30);
    current_stock INTEGER;
BEGIN
    SELECT stock_quantity
    INTO current_stock
    FROM medicine
    WHERE medicine_id = p_medicine_id;

    IF NOT FOUND THEN
        RETURN 'Medicine Not Found';
    END IF;

    IF current_stock = 0 THEN
        stock_status := 'Out of Stock';
    ELSIF current_stock <= 10 THEN
        stock_status := 'Low Stock';
    ELSE
        stock_status := 'In Stock';
    END IF;

    RETURN stock_status;
END;
$$;


-- Function 3: Calculate Patient Total Payments, Returns the total amount paid by a patient. Only payments with a Paid status are included.
CREATE OR REPLACE FUNCTION calculate_patient_total_payments(p_patient_id INTEGER)
RETURNS NUMERIC(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    total_paid NUMERIC(10,2);
BEGIN
    SELECT COALESCE(SUM(pay.amount), 0)
    INTO total_paid
    FROM payment pay
    JOIN visit v
        ON pay.visit_id = v.visit_id
    JOIN appointment a
        ON v.appointment_id = a.appointment_id
    WHERE a.patient_id = p_patient_id
      AND pay.payment_status = 'Paid';

    RETURN total_paid;
END;
$$;


-- Function 4: record a payment and return its generated identifier.
CREATE OR REPLACE FUNCTION record_payment(
    p_visit_id INTEGER, p_date DATE, p_amount NUMERIC, p_method TEXT, p_status TEXT
) RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE new_payment_id INTEGER;
BEGIN
    INSERT INTO payment(visit_id, payment_date, amount, payment_method, payment_status)
    VALUES(p_visit_id, p_date, p_amount, p_method, p_status)
    RETURNING payment_id INTO new_payment_id;
    RETURN new_payment_id;
END;
$$;
