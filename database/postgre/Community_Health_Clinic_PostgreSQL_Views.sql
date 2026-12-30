-- Four reusable PostgreSQL reporting views. security_invoker preserves table RLS.
CREATE OR REPLACE VIEW vw_appointment_details WITH (security_invoker = true) AS
SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.reason, a.status,
       p.patient_id, p.first_name || ' ' || p.last_name AS patient_name,
       s.staff_id, s.first_name || ' ' || s.last_name AS staff_name, s.role AS staff_role
FROM appointment a JOIN patient p USING(patient_id) JOIN staff s USING(staff_id);

CREATE OR REPLACE VIEW vw_monthly_visit_summary WITH (security_invoker = true) AS
SELECT to_char(visit_date, 'YYYY-MM') AS visit_month, COUNT(*) AS total_visits,
       COUNT(DISTINCT patient_id) AS unique_patients
FROM visit GROUP BY to_char(visit_date, 'YYYY-MM');

CREATE OR REPLACE VIEW vw_diagnosis_frequency WITH (security_invoker = true) AS
SELECT d.diagnosis_id, d.diagnosis_name, d.diagnosis_code,
       COUNT(vd.visit_diagnosis_id) AS diagnosis_count
FROM diagnosis d LEFT JOIN visit_diagnosis vd USING(diagnosis_id)
GROUP BY d.diagnosis_id, d.diagnosis_name, d.diagnosis_code;

CREATE OR REPLACE VIEW vw_medicine_inventory WITH (security_invoker = true) AS
SELECT medicine_id, medicine_name, category, unit_price, stock_quantity,
       unit_price * stock_quantity AS inventory_value,
       CASE WHEN stock_quantity = 0 THEN 'Out of stock'
            WHEN stock_quantity <= 10 THEN 'Low stock' ELSE 'In stock' END AS stock_status
FROM medicine;
