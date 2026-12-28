-- Community Health Clinic
-- Stage 3: PostgreSQL Views

-- View 1: Patient Appointment View
-- Displays patient details, appointments and assigned staff.

CREATE OR REPLACE VIEW patient_appointment_view AS
SELECT
    p.patient_id,
    p.first_name,
    p.last_name,
    p.phone,
    a.appointment_id,
    a.appointment_date,
    a.appointment_time,
    a.status,
    s.first_name AS staff_first_name,
    s.last_name AS staff_last_name,
    s.role AS staff_role
FROM patient p
JOIN appointment a
    ON p.patient_id = a.patient_id
JOIN staff s
    ON a.staff_id = s.staff_id;


-- View 2: Completed Visit View
-- Displays completed visits with patient and attending staff details.

CREATE OR REPLACE VIEW completed_visit_view AS
SELECT
    v.visit_id,
    v.visit_date,
    p.patient_id,
    p.first_name AS patient_first_name,
    p.last_name AS patient_last_name,
    s.first_name AS staff_first_name,
    s.last_name AS staff_last_name,
    s.role AS staff_role
FROM visit v
JOIN appointment a
    ON v.appointment_id = a.appointment_id
JOIN patient p
    ON a.patient_id = p.patient_id
JOIN staff s
    ON a.staff_id = s.staff_id;


-- View 3: Prescription Details View
-- Displays prescriptions, patients, prescribing staff and medicines.

CREATE OR REPLACE VIEW prescription_details_view AS
SELECT
    pr.prescription_id,
    pr.prescription_date,
    p.patient_id,
    p.first_name AS patient_first_name,
    p.last_name AS patient_last_name,
    s.first_name AS staff_first_name,
    s.last_name AS staff_last_name,
    m.medicine_id,
    m.medicine_name,
    pi.quantity,
    pi.duration_days
FROM prescription pr
JOIN visit v
    ON pr.visit_id = v.visit_id
JOIN appointment a
    ON v.appointment_id = a.appointment_id
JOIN patient p
    ON a.patient_id = p.patient_id
JOIN staff s
    ON pr.staff_id = s.staff_id
JOIN prescription_item pi
    ON pr.prescription_id = pi.prescription_id
JOIN medicine m
    ON pi.medicine_id = m.medicine_id;


-- View 4: Payment Details View
-- Displays payment information alongside patient details.

CREATE OR REPLACE VIEW payment_details_view AS
SELECT
    pay.payment_id,
    pay.payment_date,
    pay.amount,
    pay.payment_method,
    pay.payment_status,
    v.visit_id,
    p.patient_id,
    p.first_name AS patient_first_name,
    p.last_name AS patient_last_name
FROM payment pay
JOIN visit v
    ON pay.visit_id = v.visit_id
JOIN appointment a
    ON v.appointment_id = a.appointment_id
JOIN patient p
    ON a.patient_id = p.patient_id;


-- View 5: Medicine Stock View
-- Displays medicine details and identifies medicines with low stock.

CREATE OR REPLACE VIEW medicine_stock_view AS
SELECT
    medicine_id,
    medicine_name,
    category,
    unit_price,
    stock_quantity,
    CASE
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity <= 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM medicine;
