-- Run against a disposable PostgreSQL database with the project schema and sample data.
-- Transaction 1: create a prescription item then roll back both the row and stock decrement.
BEGIN;
INSERT INTO prescription(visit_id, staff_id, prescription_date, instructions)
VALUES (1, 1, CURRENT_DATE, 'Transaction demonstration') RETURNING prescription_id;
-- Use an unused prescription ID returned above when running the next statement.
SAVEPOINT before_item;
INSERT INTO prescription_item(prescription_id, medicine_id, dosage, duration_days, quantity)
VALUES (128, 1, 'As directed', 1, 1);
ROLLBACK TO SAVEPOINT before_item;
ROLLBACK;

-- Transaction 2: mark a booked visit complete and record its payment atomically.
-- This changes sample data; run only once on a disposable copy.
BEGIN;
UPDATE appointment SET status='Completed' WHERE appointment_id=11;
SELECT record_payment((SELECT visit_id FROM visit WHERE appointment_id=11),
                      CURRENT_DATE, 25.00, 'Cash', 'Paid');
COMMIT;
