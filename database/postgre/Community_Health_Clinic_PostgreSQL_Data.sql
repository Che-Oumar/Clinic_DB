
-- Community Health Clinic Stage 3: PostgreSQL Data
-- Part 1: Patient, Staff, Medicine and Diagnosis
-- All records below are fictional sample data.

BEGIN;

-- 1. PATIENT
INSERT INTO patient
(patient_id, first_name, last_name, date_of_birth, phone, email, address)
VALUES
(1, 'Alicia', 'James', '1990-04-12', '555-0101', 'alicia.james@example.com', '12 Palm Avenue'),
(2, 'Marcus', 'Brown', '1985-09-23', '555-0102', 'marcus.brown@example.com', '8 Ocean Drive'),
(3, 'Keisha', 'Thomas', '2001-02-08', '555-0103', 'keisha.thomas@example.com', '41 Hill Street'),
(4, 'Daniel', 'Williams', '1978-11-30', '555-0104', 'daniel.williams@example.com', '6 Garden Road'),
(5, 'Nia', 'Roberts', '1995-06-17', '555-0105', 'nia.roberts@example.com', '23 Bay Street'),
(6, 'Andre', 'Clarke', '1969-01-05', '555-0106', 'andre.clarke@example.com', '19 Cedar Lane'),
(7, 'Sasha', 'Miller', '2010-08-14', '555-0107', 'sasha.miller@example.com', '3 School Road'),
(8, 'Joel', 'Francis', '1992-12-02', '555-0108', 'joel.francis@example.com', '77 Market Street'),
(9, 'Renee', 'Grant', '1988-03-26', '555-0109', 'renee.grant@example.com', '15 King Street'),
(10, 'Peter', 'Lewis', '1974-07-19', '555-0110', 'peter.lewis@example.com', '29 River Road');

-- 2. STAFF
INSERT INTO staff
(staff_id, first_name, last_name, role, phone, email)
VALUES
(1, 'Grace', 'Morgan', 'Doctor', '555-1001', 'grace.morgan@clinic.example'),
(2, 'Ethan', 'Joseph', 'Doctor', '555-1002', 'ethan.joseph@clinic.example'),
(3, 'Maya', 'Baptiste', 'Nurse', '555-1003', 'maya.baptiste@clinic.example'),
(4, 'Noah', 'Davis', 'Receptionist', '555-1004', 'noah.davis@clinic.example'),
(5, 'Olivia', 'King', 'Pharmacist', '555-1005', 'olivia.king@clinic.example');

-- 3. MEDICINE
INSERT INTO medicine
(medicine_id, medicine_name, category, unit_price, stock_quantity)
VALUES
(1, 'Paracetamol 500mg', 'Pain relief', 4.50, 200),
(2, 'Amoxicillin 250mg', 'Antibiotic', 12.00, 100),
(3, 'Cetirizine 10mg', 'Antihistamine', 6.75, 120),
(4, 'Ibuprofen 200mg', 'Anti-inflammatory', 5.25, 150),
(5, 'Omeprazole 20mg', 'Acid reducer', 9.50, 80),
(6, 'Loratadine 10mg', 'Antihistamine', 7.00, 90),
(7, 'Salbutamol Inhaler', 'Respiratory', 18.00, 35),
(8, 'Oral Rehydration Salts', 'Rehydration', 3.25, 180),
(9, 'Metformin 500mg', 'Diabetes care', 8.50, 110),
(10, 'Hydrocortisone Cream 1%', 'Topical treatment', 6.00, 60);

-- 4. DIAGNOSIS
INSERT INTO diagnosis
(diagnosis_id, diagnosis_name, diagnosis_code, description)
VALUES
(1, 'Common cold', 'J00', 'Acute common cold.'),
(2, 'Essential hypertension', 'I10', 'Primary high blood pressure.'),
(3, 'Type 2 diabetes mellitus', 'E11', 'Type 2 diabetes mellitus.'),
(4, 'Allergic rhinitis', 'J30.9', 'Allergic inflammation of the nasal passages.'),
(5, 'Acute pharyngitis', 'J02.9', 'Acute inflammation of the throat.'),
(6, 'Gastroesophageal reflux disease', 'K21.9', 'Reflux disease.'),
(7, 'Tension-type headache', 'G44.2', 'Tension-type headache.'),
(8, 'Acute bronchitis', 'J20.9', 'Acute bronchitis.'),
(9, 'Dermatitis', 'L30.9', 'Inflammation of the skin.'),
(10, 'Dehydration', 'E86.0', 'Dehydration.');



-- 5. APPOINTMENT
INSERT INTO appointment
(appointment_id, patient_id, staff_id, appointment_date,
 appointment_time, reason, status)
VALUES
(1, 1, 1, '2025-01-06', '09:00', 'Persistent headache', 'Completed'),
(2, 2, 2, '2025-01-06', '10:00', 'Routine blood pressure review', 'Completed'),
(3, 3, 1, '2025-01-07', '09:30', 'Cold symptoms', 'Completed'),
(4, 4, 2, '2025-01-07', '11:00', 'Diabetes follow-up', 'Completed'),
(5, 5, 1, '2025-01-08', '09:00', 'Seasonal allergy symptoms', 'Completed'),
(6, 6, 2, '2025-01-08', '10:30', 'Stomach discomfort', 'Completed'),
(7, 7, 1, '2025-01-09', '09:00', 'Sore throat', 'Completed'),
(8, 8, 2, '2025-01-09', '11:30', 'Cough and chest congestion', 'Completed'),
(9, 9, 1, '2025-01-10', '10:00', 'Skin irritation', 'Completed'),
(10, 10, 2, '2025-01-10', '13:00', 'Review after dehydration', 'Completed'),
(11, 1, 1, '2025-02-03', '09:00', 'Follow-up consultation', 'Scheduled'),
(12, 3, 2, '2025-02-03', '10:00', 'General check-up', 'Cancelled');

-- 6. VISIT
INSERT INTO visit
(visit_id, appointment_id, patient_id, staff_id, visit_date, notes)
VALUES
(1, 1, 1, 1, '2025-01-06', 'Patient reported a recurring headache.'),
(2, 2, 2, 2, '2025-01-06', 'Blood pressure reviewed; follow-up advised.'),
(3, 3, 3, 1, '2025-01-07', 'Mild cold symptoms reported.'),
(4, 4, 4, 2, '2025-01-07', 'Diabetes management reviewed.'),
(5, 5, 5, 1, '2025-01-08', 'Seasonal allergy symptoms assessed.'),
(6, 6, 6, 2, '2025-01-08', 'Patient reported acid reflux symptoms.'),
(7, 7, 7, 1, '2025-01-09', 'Sore throat assessed.'),
(8, 8, 8, 2, '2025-01-09', 'Cough and congestion assessed.'),
(9, 9, 9, 1, '2025-01-10', 'Skin irritation examined.'),
(10, 10, 10, 2, '2025-01-10', 'Patient assessed for dehydration.');

-- 7. VISIT_DIAGNOSIS
INSERT INTO visit_diagnosis
(visit_diagnosis_id, visit_id, diagnosis_id)
VALUES
(1, 1, 7),
(2, 2, 2),
(3, 3, 1),
(4, 4, 3),
(5, 5, 4),
(6, 6, 6),
(7, 7, 5),
(8, 8, 8),
(9, 9, 9),
(10, 10, 10);

-- 8. PRESCRIPTION
INSERT INTO prescription
(prescription_id, visit_id, staff_id, prescription_date, instructions)
VALUES
(1, 1, 1, '2025-01-06', 'Use only as directed by the clinician.'),
(2, 2, 2, '2025-01-06', 'Continue the prescribed treatment and attend follow-up.'),
(3, 3, 1, '2025-01-07', 'Use only as directed by the clinician.'),
(4, 4, 2, '2025-01-07', 'Take as directed and follow the care plan.'),
(5, 5, 1, '2025-01-08', 'Use only as directed by the clinician.'),
(6, 6, 2, '2025-01-08', 'Take as directed by the clinician.'),
(7, 7, 1, '2025-01-09', 'Use only as directed by the clinician.'),
(8, 8, 2, '2025-01-09', 'Use only as directed by the clinician.'),
(9, 9, 1, '2025-01-10', 'Apply only as directed by the clinician.'),
(10, 10, 2, '2025-01-10', 'Follow the clinician''s instructions.');


-- 9. PRESCRIPTION_ITEM
INSERT INTO prescription_item
(prescription_item_id, prescription_id, medicine_id,
 dosage, duration_days, quantity)
VALUES
(1, 1, 1, 'As directed by the clinician', 3, 9),
(2, 2, 4, 'As directed by the clinician', 5, 15),
(3, 3, 1, 'As directed by the clinician', 3, 9),
(4, 4, 9, 'As directed by the clinician', 30, 60),
(5, 5, 3, 'As directed by the clinician', 7, 7),
(6, 6, 5, 'As directed by the clinician', 14, 14),
(7, 7, 1, 'As directed by the clinician', 3, 9),
(8, 8, 7, 'As directed by the clinician', 7, 1),
(9, 9, 10, 'Apply as directed by the clinician', 7, 1),
(10, 10, 8, 'Prepare and use as directed', 2, 4);

-- 10. PAYMENT
INSERT INTO payment
(payment_id, visit_id, payment_date, amount, payment_method, payment_status)
VALUES
(1, 1, '2025-01-06', 75.00, 'Cash', 'Paid'),
(2, 2, '2025-01-06', 90.00, 'Card', 'Paid'),
(3, 3, '2025-01-07', 65.00, 'Insurance', 'Pending'),
(4, 4, '2025-01-07', 100.00, 'Card', 'Paid'),
(5, 5, '2025-01-08', 70.00, 'Cash', 'Paid'),
(6, 6, '2025-01-08', 85.00, 'Insurance', 'Pending'),
(7, 7, '2025-01-09', 60.00, 'Cash', 'Paid'),
(8, 8, '2025-01-09', 95.00, 'Card', 'Paid'),
(9, 9, '2025-01-10', 55.00, 'Cash', 'Waived'),
(10, 10, '2025-01-10', 50.00, 'Insurance', 'Paid');

COMMIT;



-- Reset identity sequences after inserting explicit IDs

SELECT setval(pg_get_serial_sequence('patient', 'patient_id'),
              COALESCE(MAX(patient_id), 1), MAX(patient_id) IS NOT NULL)
FROM patient;

SELECT setval(pg_get_serial_sequence('staff', 'staff_id'),
              COALESCE(MAX(staff_id), 1), MAX(staff_id) IS NOT NULL)
FROM staff;

SELECT setval(pg_get_serial_sequence('medicine', 'medicine_id'),
              COALESCE(MAX(medicine_id), 1), MAX(medicine_id) IS NOT NULL)
FROM medicine;

SELECT setval(pg_get_serial_sequence('diagnosis', 'diagnosis_id'),
              COALESCE(MAX(diagnosis_id), 1), MAX(diagnosis_id) IS NOT NULL)
FROM diagnosis;

SELECT setval(pg_get_serial_sequence('appointment', 'appointment_id'),
              COALESCE(MAX(appointment_id), 1), MAX(appointment_id) IS NOT NULL)
FROM appointment;

SELECT setval(pg_get_serial_sequence('visit', 'visit_id'),
              COALESCE(MAX(visit_id), 1), MAX(visit_id) IS NOT NULL)
FROM visit;

SELECT setval(pg_get_serial_sequence('visit_diagnosis', 'visit_diagnosis_id'),
              COALESCE(MAX(visit_diagnosis_id), 1), MAX(visit_diagnosis_id) IS NOT NULL)
FROM visit_diagnosis;

SELECT setval(pg_get_serial_sequence('prescription', 'prescription_id'),
              COALESCE(MAX(prescription_id), 1), MAX(prescription_id) IS NOT NULL)
FROM prescription;

SELECT setval(pg_get_serial_sequence('prescription_item', 'prescription_item_id'),
              COALESCE(MAX(prescription_item_id), 1), MAX(prescription_item_id) IS NOT NULL)
FROM prescription_item;

SELECT setval(pg_get_serial_sequence('payment', 'payment_id'),
              COALESCE(MAX(payment_id), 1), MAX(payment_id) IS NOT NULL)
FROM payment;



SELECT 'patient' AS table_name, COUNT(*) AS total_records FROM patient
UNION ALL
SELECT 'staff', COUNT(*) FROM staff
UNION ALL
SELECT 'medicine', COUNT(*) FROM medicine
UNION ALL
SELECT 'diagnosis', COUNT(*) FROM diagnosis
UNION ALL
SELECT 'appointment', COUNT(*) FROM appointment
UNION ALL
SELECT 'visit', COUNT(*) FROM visit
UNION ALL
SELECT 'visit_diagnosis', COUNT(*) FROM visit_diagnosis
UNION ALL
SELECT 'prescription', COUNT(*) FROM prescription
UNION ALL
SELECT 'prescription_item', COUNT(*) FROM prescription_item
UNION ALL
SELECT 'payment', COUNT(*) FROM payment;
