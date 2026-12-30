-- Supabase RLS setup. Apply after the schema has been created.
-- Supabase provides the authenticated role and auth.jwt(); do not create local test stubs here.
-- This is the canonical security SQL file. postgres_rebuild.sql mirrors this block
-- so the one-file rebuild also works in the Supabase SQL Editor.
-- No policy is granted to anon.
ALTER TABLE patient ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE medicine ENABLE ROW LEVEL SECURITY;
ALTER TABLE diagnosis ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointment ENABLE ROW LEVEL SECURITY;
ALTER TABLE visit ENABLE ROW LEVEL SECURITY;
ALTER TABLE visit_diagnosis ENABLE ROW LEVEL SECURITY;
ALTER TABLE prescription ENABLE ROW LEVEL SECURITY;
ALTER TABLE prescription_item ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON patient, staff, medicine, diagnosis, appointment,
    visit, visit_diagnosis, prescription, prescription_item, payment TO authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated;

DROP POLICY IF EXISTS patient_self_read ON patient;
CREATE POLICY patient_self_read ON patient FOR SELECT TO authenticated
USING (patient_id = NULLIF(auth.jwt()->'app_metadata'->>'patient_id', '')::INTEGER);
DROP POLICY IF EXISTS clinic_staff_patient_access ON patient;
CREATE POLICY clinic_staff_patient_access ON patient FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_staff_access ON staff;
CREATE POLICY clinic_staff_staff_access ON staff FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','pharmacist','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_appointment_access ON appointment;
CREATE POLICY clinic_staff_appointment_access ON appointment FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_visit_access ON visit;
CREATE POLICY clinic_staff_visit_access ON visit FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_diagnosis_access ON diagnosis;
CREATE POLICY clinic_staff_diagnosis_access ON diagnosis FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_visit_diagnosis_access ON visit_diagnosis;
CREATE POLICY clinic_staff_visit_diagnosis_access ON visit_diagnosis FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_medicine_access ON medicine;
CREATE POLICY clinic_staff_medicine_access ON medicine FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_prescription_access ON prescription;
CREATE POLICY clinic_staff_prescription_access ON prescription FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_prescription_item_access ON prescription_item;
CREATE POLICY clinic_staff_prescription_item_access ON prescription_item FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_payment_access ON payment;
CREATE POLICY clinic_staff_payment_access ON payment FOR ALL TO authenticated
USING (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','admin'))
WITH CHECK (auth.jwt()->'app_metadata'->>'clinic_role' IN ('receptionist','admin'));
