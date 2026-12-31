-- Map Supabase Auth users to existing clinic records.
--  Apply supabase_security.sql, then create the Auth accounts.
-- Staff roles are read from staff.role
--Only one of each role was mapped for testing purposes

--lets you rerun mapping file if the link columns are missing.
ALTER TABLE public.staff
    ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.patient
    ADD COLUMN IF NOT EXISTS auth_user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;

-- Receptionist mapping 
UPDATE public.staff AS s
SET auth_user_id = u.id
FROM auth.users AS u
WHERE s.staff_id = 3
  AND lower(u.email) = lower('staff3@clinic.example.test')
  AND (s.auth_user_id IS NULL OR s.auth_user_id = u.id)
RETURNING s.staff_id, s.role, u.email;

-- Doctor mapping 
UPDATE public.staff AS s
SET auth_user_id = u.id
FROM auth.users AS u
WHERE s.staff_id = 1
  AND lower(u.email) = lower('staff1@clinic.example.test')
  AND (s.auth_user_id IS NULL OR s.auth_user_id = u.id)
RETURNING s.staff_id, s.role, u.email;

-- Nurse mapping 
UPDATE public.staff AS s
SET auth_user_id = u.id
FROM auth.users AS u
WHERE s.staff_id = 2
  AND lower(u.email) = lower('staff2@clinic.example.test')
  AND (s.auth_user_id IS NULL OR s.auth_user_id = u.id)
RETURNING s.staff_id, s.role, u.email;

-- Pharmacist mapping 
UPDATE public.staff AS s
SET auth_user_id = u.id
FROM auth.users AS u
WHERE s.staff_id = 4
  AND lower(u.email) = lower('staff4@clinic.example.test')
  AND (s.auth_user_id IS NULL OR s.auth_user_id = u.id)
RETURNING s.staff_id, s.role, u.email;

-- Patient mapping 
UPDATE public.patient AS p
SET auth_user_id = u.id
FROM auth.users AS u
WHERE p.patient_id = 1
  AND lower(u.email) = lower('patient1@example.test')
  AND (p.auth_user_id IS NULL OR p.auth_user_id = u.id)
RETURNING p.patient_id, u.email;
