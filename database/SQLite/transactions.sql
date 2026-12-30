-- Transaction 1: dispense a prescription and decrease stock atomically.
-- Replace IDs with existing rows before running. Rollback leaves no prescription or stock change.
BEGIN;
INSERT INTO PRESCRIPTION (visit_id, staff_id, prescription_date, instructions)
VALUES (1, 1, date('now'), 'Take as directed');
INSERT INTO PRESCRIPTION_ITEM (prescription_id, medicine_id, dosage, duration_days, quantity)
VALUES (last_insert_rowid(), 1, 'One tablet daily', 5, 5);
-- Review the new prescription and stock before choosing one:
-- COMMIT;
ROLLBACK;

-- Transaction 2: complete an appointment and record its payment as one unit.
-- This example is committed. Change IDs to an appointment with a linked visit.
BEGIN;
UPDATE APPOINTMENT SET status='Completed' WHERE appointment_id=1;
INSERT INTO PAYMENT (visit_id, payment_date, amount, payment_method, payment_status)
VALUES ((SELECT visit_id FROM VISIT WHERE appointment_id=1), date('now'), 25.00, 'Cash', 'Paid');
COMMIT;
