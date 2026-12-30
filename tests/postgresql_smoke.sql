\set ON_ERROR_STOP on
-- Run after postgres_rebuild.sql in a disposable local PostgreSQL or Supabase project.
DO $$ DECLARE n bigint; BEGIN
  SELECT SUM(x) INTO n FROM (SELECT COUNT(*) x FROM patient UNION ALL SELECT COUNT(*) FROM staff
    UNION ALL SELECT COUNT(*) FROM medicine UNION ALL SELECT COUNT(*) FROM appointment
    UNION ALL SELECT COUNT(*) FROM visit UNION ALL SELECT COUNT(*) FROM diagnosis
    UNION ALL SELECT COUNT(*) FROM visit_diagnosis UNION ALL SELECT COUNT(*) FROM prescription
    UNION ALL SELECT COUNT(*) FROM prescription_item UNION ALL SELECT COUNT(*) FROM payment) q;
  IF n < 200 THEN RAISE EXCEPTION 'sample data below minimum: %', n; END IF;
  RAISE NOTICE 'PASS sample data rows=%', n;
END $$;

DO $$ BEGIN
  BEGIN
    INSERT INTO appointment(patient_id,staff_id,appointment_date,appointment_time,reason,status)
    VALUES(999999,1,DATE '2099-01-01',TIME '08:00','invalid FK','Scheduled');
    RAISE EXCEPTION 'foreign key test did not reject invalid patient';
  EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'PASS foreign key rejection';
  END;
  BEGIN
    INSERT INTO staff(first_name,last_name,role,email) VALUES('Invalid','Role','Other','invalid-role@test.example');
    RAISE EXCEPTION 'role test did not reject invalid role';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS role check rejection';
  END;
  BEGIN
    INSERT INTO appointment(patient_id,staff_id,appointment_date,appointment_time,reason,status)
    SELECT patient_id,staff_id,appointment_date,appointment_time,'duplicate slot','Scheduled'
    FROM appointment ORDER BY appointment_id LIMIT 1;
    RAISE EXCEPTION 'unique test did not reject duplicate slot';
  EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'PASS unique appointment slot rejection';
  END;
  BEGIN
    INSERT INTO medicine(medicine_name,category,unit_price,stock_quantity)
    VALUES('negative-price-test','Test',-1,2);
    RAISE EXCEPTION 'price test did not reject negative value';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS negative price check rejection';
  END;
  BEGIN
    INSERT INTO payment(visit_id,payment_date,amount,payment_method,payment_status)
    VALUES(1,CURRENT_DATE,-1,'Cash','Paid');
    RAISE EXCEPTION 'payment test did not reject negative amount';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS negative payment check rejection';
  END;
  BEGIN
    INSERT INTO payment(visit_id,payment_date,amount,payment_method,payment_status)
    VALUES(1,CURRENT_DATE,1,'Invalid','Paid');
    RAISE EXCEPTION 'payment method test did not reject invalid method';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS payment method check rejection';
  END;
  BEGIN
    INSERT INTO visit_diagnosis(visit_id,diagnosis_id)
    SELECT visit_id,diagnosis_id FROM visit_diagnosis ORDER BY visit_diagnosis_id LIMIT 1;
    RAISE EXCEPTION 'duplicate visit-diagnosis test did not reject pair';
  EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'PASS unique visit-diagnosis rejection';
  END;
  BEGIN
    INSERT INTO appointment(patient_id,staff_id,appointment_date,appointment_time,reason,status)
    VALUES(1,1,DATE '2099-01-01',TIME '09:00','invalid status','Invalid');
    RAISE EXCEPTION 'status test did not reject invalid value';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS appointment status check rejection';
  END;
  BEGIN
    INSERT INTO prescription_item(prescription_id,medicine_id,dosage,duration_days,quantity)
    VALUES(1,2,'test',0,1);
    RAISE EXCEPTION 'duration test did not reject zero';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS prescription duration check rejection';
  END;
END $$;

DO $$ DECLARE original_stock integer; changed_stock integer; new_prescription integer;
BEGIN
  SELECT stock_quantity INTO original_stock FROM medicine WHERE medicine_id=1;
  INSERT INTO prescription(visit_id,staff_id,prescription_date,instructions)
    VALUES(1,1,CURRENT_DATE,'Automated trigger check') RETURNING prescription_id INTO new_prescription;
  INSERT INTO prescription_item(prescription_id,medicine_id,dosage,duration_days,quantity)
    VALUES(new_prescription,1,'test dose',1,3);
  SELECT stock_quantity INTO changed_stock FROM medicine WHERE medicine_id=1;
  IF changed_stock <> original_stock-3 THEN RAISE EXCEPTION 'stock decrement failed: % to %', original_stock, changed_stock; END IF;
  RAISE NOTICE 'PASS stock trigger decrement';
  BEGIN
    INSERT INTO prescription_item(prescription_id,medicine_id,dosage,duration_days,quantity)
      VALUES(new_prescription,1,'too much',1,999999);
    RAISE EXCEPTION 'trigger did not reject insufficient stock';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'trigger did not reject insufficient stock' THEN RAISE; END IF;
    IF SQLERRM NOT LIKE 'Insufficient stock%' THEN RAISE; END IF;
    RAISE NOTICE 'PASS insufficient stock rejection';
  END;
END $$;

-- Verify the appointment and payment changes both disappear after rollback.
CREATE TEMP TABLE validation_baseline AS
SELECT (SELECT COUNT(*) FROM payment WHERE visit_id=1) AS payment_count;
BEGIN;
SAVEPOINT before_workflow;
UPDATE appointment SET status='Cancelled' WHERE appointment_id=1;
SELECT record_payment(1,CURRENT_DATE,1.00,'Cash','Pending');
ROLLBACK TO SAVEPOINT before_workflow;
COMMIT;
DO $$ BEGIN
  IF (SELECT status FROM appointment WHERE appointment_id=1) <> 'Completed' THEN RAISE EXCEPTION 'appointment rollback failed'; END IF;
  IF (SELECT COUNT(*) FROM payment WHERE visit_id=1) <> (SELECT payment_count FROM validation_baseline) THEN RAISE EXCEPTION 'payment rollback failed'; END IF;
  RAISE NOTICE 'PASS multi-step rollback';
END $$;

-- Verify the multi-step commit path on the disposable test database.
BEGIN;
UPDATE appointment SET status='Completed' WHERE appointment_id=1;
SELECT record_payment(1,CURRENT_DATE,1.00,'Cash','Pending');
COMMIT;
DO $$ BEGIN
  IF (SELECT COUNT(*) FROM payment WHERE visit_id=1) <> (SELECT payment_count + 1 FROM validation_baseline) THEN RAISE EXCEPTION 'payment commit failed'; END IF;
  RAISE NOTICE 'PASS multi-step commit';
END $$;

-- Locally emulate Supabase JWT claims through the auth.jwt() test stub.
SET ROLE authenticated;
SELECT set_config('request.jwt.claims','{"app_metadata":{"patient_id":"1"}}',false);
DO $$ BEGIN
  IF (SELECT COUNT(*) FROM patient) <> 1 THEN RAISE EXCEPTION 'patient self-read policy failed'; END IF;
  RAISE NOTICE 'PASS patient self-read policy';
END $$;
RESET ROLE;
SET ROLE authenticated;
SELECT set_config('request.jwt.claims','{"app_metadata":{"clinic_role":"pharmacist"}}',false);
DO $$ BEGIN
  IF (SELECT COUNT(*) FROM payment) <> 0 THEN RAISE EXCEPTION 'pharmacist should not read payments'; END IF;
  IF (SELECT COUNT(*) FROM medicine) = 0 THEN RAISE EXCEPTION 'pharmacist should read medicine'; END IF;
  RAISE NOTICE 'PASS contrasting pharmacist policy';
END $$;
RESET ROLE;
SET ROLE authenticated;
SELECT set_config('request.jwt.claims','{"app_metadata":{"clinic_role":"receptionist"}}',false);
DO $$ BEGIN
  IF (SELECT COUNT(*) FROM payment) = 0 THEN RAISE EXCEPTION 'receptionist should read payments'; END IF;
  IF (SELECT COUNT(*) FROM visit) <> 0 THEN RAISE EXCEPTION 'receptionist should not read clinical visits'; END IF;
  RAISE NOTICE 'PASS contrasting receptionist policy';
END $$;
RESET ROLE;
