-- PostgreSQL transaction 1: prescription and stock adjustment.
-- Run against a disposable copy. ROLLBACK demonstrates all-or-nothing behaviour.
BEGIN;
INSERT INTO PRESCRIPTION (visit_id, staff_id, prescription_date, instructions)
VALUES (1, 1, CURRENT_DATE::text, 'Take as directed') RETURNING prescription_id;
-- Use the returned prescription_id in the item insert in the SQL editor.
-- The trigger checks stock and decrements it atomically.
INSERT INTO PRESCRIPTION_ITEM (prescription_id, medicine_id, dosage, duration_days, quantity)
VALUES (1, 1, 'One tablet daily', 5, 5);
ROLLBACK;

-- PostgreSQL transaction 2: complete an appointment and record a payment.
BEGIN;
UPDATE APPOINTMENT SET status='Completed' WHERE appointment_id=1;
SELECT record_payment((SELECT visit_id FROM VISIT WHERE appointment_id=1), CURRENT_DATE, 25.00, 'Cash', 'Paid');
COMMIT;
