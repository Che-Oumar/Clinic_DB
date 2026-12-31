-- Supabase Auth mapping and Row Level Security for the clinic database.
-- Auth users are mapped to patient/staff records by UUID. Staff role comes from staff.role.

ALTER TABLE public.patient
    ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.staff
    ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;

CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS TEXT
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT COALESCE(
        (SELECT lower(s.role)
         FROM public.staff AS s
         WHERE s.auth_user_id = (SELECT auth.uid())),
        CASE
            WHEN lower(COALESCE((SELECT auth.jwt())->'app_metadata'->>'clinic_role', ''))
                 IN ('admin', 'administrator') THEN 'admin'
            WHEN EXISTS (
                SELECT 1 FROM public.patient AS p
                WHERE p.auth_user_id = (SELECT auth.uid())
            ) THEN 'patient'
            ELSE NULL
        END
    );
$$;

CREATE OR REPLACE FUNCTION public.get_current_patient_id()
RETURNS INTEGER
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT p.patient_id
    FROM public.patient AS p
    WHERE p.auth_user_id = (SELECT auth.uid());
$$;

REVOKE ALL ON FUNCTION public.get_user_role() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_user_role() TO authenticated;
REVOKE ALL ON FUNCTION public.get_current_patient_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_current_patient_id() TO authenticated;

ALTER TABLE public.patient ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicine ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diagnosis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visit ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visit_diagnosis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prescription ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prescription_item ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment ENABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.patient, public.staff, public.medicine,
    public.diagnosis, public.appointment, public.visit, public.visit_diagnosis,
    public.prescription, public.prescription_item, public.payment TO authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated;
REVOKE ALL ON FUNCTION public.record_payment(INTEGER, DATE, NUMERIC, TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.record_payment(INTEGER, DATE, NUMERIC, TEXT, TEXT) TO authenticated;

DROP POLICY IF EXISTS patient_self_read ON public.patient;
CREATE POLICY patient_self_read ON public.patient FOR SELECT TO authenticated
USING (patient_id = (SELECT public.get_current_patient_id()));
DROP POLICY IF EXISTS clinic_staff_patient_access ON public.patient;
CREATE POLICY clinic_staff_patient_access ON public.patient FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_staff_access ON public.staff;
CREATE POLICY clinic_staff_staff_access ON public.staff FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','pharmacist','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_appointment_access ON public.appointment;
CREATE POLICY clinic_staff_appointment_access ON public.appointment FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('receptionist','doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_visit_access ON public.visit;
CREATE POLICY clinic_staff_visit_access ON public.visit FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_diagnosis_access ON public.diagnosis;
CREATE POLICY clinic_staff_diagnosis_access ON public.diagnosis FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_visit_diagnosis_access ON public.visit_diagnosis;
CREATE POLICY clinic_staff_visit_diagnosis_access ON public.visit_diagnosis FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','nurse','admin'));
DROP POLICY IF EXISTS clinic_staff_medicine_access ON public.medicine;
CREATE POLICY clinic_staff_medicine_access ON public.medicine FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_prescription_access ON public.prescription;
CREATE POLICY clinic_staff_prescription_access ON public.prescription FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_prescription_item_access ON public.prescription_item;
CREATE POLICY clinic_staff_prescription_item_access ON public.prescription_item FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('doctor','pharmacist','admin'));
DROP POLICY IF EXISTS clinic_staff_payment_access ON public.payment;
CREATE POLICY clinic_staff_payment_access ON public.payment FOR ALL TO authenticated
USING ((SELECT public.get_user_role()) IN ('receptionist','admin'))
WITH CHECK ((SELECT public.get_user_role()) IN ('receptionist','admin'));
