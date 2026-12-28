-- Community Health Clinic
-- Stage 3: PostgreSQL Transaction

-- Transaction: Demonstrate safe medicine stock adjustment
-- The stock change is rolled back so the original data is preserved.

BEGIN;

-- Create a savepoint before making changes.
SAVEPOINT before_stock_adjustment;

-- Temporarily increase the stock of medicine ID 1 by 5.
UPDATE medicine
SET stock_quantity = stock_quantity + 5
WHERE medicine_id = 1;

-- Check the updated stock quantity.
SELECT
    medicine_id,
    medicine_name,
    stock_quantity
FROM medicine
WHERE medicine_id = 1;

-- Undo the temporary stock adjustment.
ROLLBACK TO SAVEPOINT before_stock_adjustment;

-- Confirm that the original stock quantity is restored.
SELECT
    medicine_id,
    medicine_name,
    stock_quantity
FROM medicine
WHERE medicine_id = 1;

-- Complete the transaction.
COMMIT;
