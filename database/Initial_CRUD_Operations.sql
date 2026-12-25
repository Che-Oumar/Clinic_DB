
-- ============================================================
-- PATIENT: Create, Read, Update, Delete
-- ============================================================
-- CREATE
INSERT INTO PATIENT (first_name, last_name, date_of_birth, phone, email, address)
VALUES ('Ava', 'Rivera', '1990-04-12', '555-0101', 'ava.rivera@example.com', '12 Example Street');

-- READ: all patients
SELECT patient_id, first_name, last_name, date_of_birth, phone, email, address
FROM PATIENT
ORDER BY last_name, first_name;

-- READ: one patient (change the ID)
SELECT * FROM PATIENT WHERE patient_id = 1;

-- UPDATE: change contact information (change the ID and values)
UPDATE PATIENT
SET phone = '555-0102', address = '14 Example Street'
WHERE patient_id = 1;

-- DELETE: remove a patient only if no related records prevent it (change the ID)
DELETE FROM PATIENT WHERE patient_id = 1;

-- ============================================================
-- STAFF: Create, Read, Update, Delete
-- Valid role values: Doctor, Nurse, Receptionist, Pharmacist
-- ============================================================
INSERT INTO STAFF (first_name, last_name, role, phone, email)
VALUES ('Jordan', 'Lee', 'Doctor', '555-0201', 'jordan.lee@example.com');

SELECT staff_id, first_name, last_name, role, phone, email
FROM STAFF ORDER BY last_name, first_name;

SELECT * FROM STAFF WHERE staff_id = 1;

UPDATE STAFF SET phone = '555-0202' WHERE staff_id = 1;

-- A staff member referenced by appointments/visits/prescriptions cannot be deleted.
DELETE FROM STAFF WHERE staff_id = 1;

-- ============================================================
-- APPOINTMENT: Create, Read, Update, Delete
-- patient_id and staff_id must already exist.
-- Valid status values: Scheduled, Completed, Cancelled, No-show
-- A staff member cannot have two appointments at the same date/time.
-- ============================================================
INSERT INTO APPOINTMENT
    (patient_id, staff_id, appointment_date, appointment_time, reason, status)
VALUES
    (1, 1, '2026-12-01', '09:30', 'Routine checkup', 'Scheduled');

SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.reason,
       a.status, p.first_name || ' ' || p.last_name AS patient,
       s.first_name || ' ' || s.last_name AS staff_member
FROM APPOINTMENT AS a
JOIN PATIENT AS p ON p.patient_id = a.patient_id
JOIN STAFF AS s ON s.staff_id = a.staff_id
ORDER BY a.appointment_date, a.appointment_time;

SELECT * FROM APPOINTMENT WHERE appointment_id = 1;

UPDATE APPOINTMENT SET status = 'Completed' WHERE appointment_id = 1;

-- Delete only if no VISIT record refers to this appointment.
DELETE FROM APPOINTMENT WHERE appointment_id = 1;

-- ============================================================
-- MEDICINE: Create, Read, Update, Delete
-- ============================================================
INSERT INTO MEDICINE (medicine_name, category, unit_price, stock_quantity)
VALUES ('Example medicine', 'Pain relief', 5.50, 25);

SELECT medicine_id, medicine_name, category, unit_price, stock_quantity
FROM MEDICINE ORDER BY medicine_name;

SELECT * FROM MEDICINE WHERE medicine_id = 1;

UPDATE MEDICINE
SET unit_price = 6.00, stock_quantity = 30
WHERE medicine_id = 1;

-- A medicine referenced by prescription items cannot be deleted.
DELETE FROM MEDICINE WHERE medicine_id = 1;

-- ============================================================
-- DIAGNOSIS: Create, Read, Update, Delete
-- ============================================================
INSERT INTO DIAGNOSIS (diagnosis_name, diagnosis_code, description)
VALUES ('Example diagnosis', 'EX-001', 'Example description');

SELECT diagnosis_id, diagnosis_name, diagnosis_code, description
FROM DIAGNOSIS ORDER BY diagnosis_name;

SELECT * FROM DIAGNOSIS WHERE diagnosis_id = 1;

UPDATE DIAGNOSIS
SET description = 'Updated example description'
WHERE diagnosis_id = 1;

-- A diagnosis linked to a visit cannot be deleted.
DELETE FROM DIAGNOSIS WHERE diagnosis_id = 1;


