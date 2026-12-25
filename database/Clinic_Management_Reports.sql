
-- ============================================================
-- REUSABLE REPORTING VIEWS (4)
-- ============================================================

-- View 1: appointment schedule with patient and staff names
CREATE VIEW IF NOT EXISTS vw_appointment_details AS
SELECT a.appointment_id, a.appointment_date, a.appointment_time,
       a.reason, a.status,
       p.patient_id, p.first_name || ' ' || p.last_name AS patient_name,
       s.staff_id, s.first_name || ' ' || s.last_name AS staff_name,
       s.role AS staff_role
FROM APPOINTMENT AS a
JOIN PATIENT AS p ON p.patient_id = a.patient_id
JOIN STAFF AS s ON s.staff_id = a.staff_id;

-- View 2: monthly visit volume
CREATE VIEW IF NOT EXISTS vw_monthly_visit_summary AS
SELECT strftime('%Y-%m', visit_date) AS visit_month,
       COUNT(*) AS total_visits,
       COUNT(DISTINCT patient_id) AS unique_patients
FROM VISIT
GROUP BY strftime('%Y-%m', visit_date);

-- View 3: diagnosis frequency across visits
CREATE VIEW IF NOT EXISTS vw_diagnosis_frequency AS
SELECT d.diagnosis_id, d.diagnosis_name, d.diagnosis_code,
       COUNT(vd.visit_diagnosis_id) AS diagnosis_count
FROM DIAGNOSIS AS d
LEFT JOIN VISIT_DIAGNOSIS AS vd ON vd.diagnosis_id = d.diagnosis_id
GROUP BY d.diagnosis_id, d.diagnosis_name, d.diagnosis_code;

-- View 4: medicine stock and value on hand
CREATE VIEW IF NOT EXISTS vw_medicine_inventory AS
SELECT medicine_id, medicine_name, category, unit_price, stock_quantity,
       unit_price * stock_quantity AS inventory_value,
       CASE WHEN stock_quantity = 0 THEN 'Out of stock'
            WHEN stock_quantity <= 10 THEN 'Low stock'
            ELSE 'In stock' END AS stock_status
FROM MEDICINE;

-- ============================================================
-- 6 BASIC / INTERMEDIATE REPORT QUERIES
-- ============================================================

-- Q1. Patient directory
SELECT patient_id, first_name, last_name, date_of_birth, phone, email
FROM PATIENT
ORDER BY last_name, first_name;

-- Q2. Appointment schedule for a chosen date range
SELECT appointment_id, appointment_date, appointment_time, patient_name,
       staff_name, reason, status
FROM vw_appointment_details
WHERE appointment_date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY appointment_date, appointment_time;

-- Q3. Upcoming appointments that are still scheduled
SELECT appointment_id, appointment_date, appointment_time, patient_name,
       staff_name, reason
FROM vw_appointment_details
WHERE status = 'Scheduled'
  AND appointment_date >= date('now')
ORDER BY appointment_date, appointment_time;

-- Q4. Staff directory by role
SELECT staff_id, first_name, last_name, role, phone, email
FROM STAFF
ORDER BY role, last_name, first_name;

-- Q5. Inventory requiring attention (threshold can be changed)
SELECT medicine_id, medicine_name, category, stock_quantity, stock_status
FROM vw_medicine_inventory
WHERE stock_quantity <= 10
ORDER BY stock_quantity, medicine_name;

-- Q6. Payments awaiting settlement
SELECT payment_id, visit_id, payment_date, amount, payment_method, payment_status
FROM PAYMENT
WHERE payment_status = 'Pending'
ORDER BY payment_date, payment_id;

-- ============================================================
-- 6 JOIN / AGGREGATE REPORT QUERIES
-- ============================================================

-- Q7. Appointment volume and status by staff member
SELECT s.staff_id, s.first_name || ' ' || s.last_name AS staff_name,
       s.role, COUNT(a.appointment_id) AS appointment_count,
       SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN a.status = 'No-show' THEN 1 ELSE 0 END) AS no_shows
FROM STAFF AS s
LEFT JOIN APPOINTMENT AS a ON a.staff_id = s.staff_id
GROUP BY s.staff_id, staff_name, s.role
ORDER BY appointment_count DESC, staff_name;

-- Q8. Patient visit history
SELECT p.patient_id, p.first_name || ' ' || p.last_name AS patient_name,
       v.visit_id, v.visit_date, s.first_name || ' ' || s.last_name AS clinician,
       v.notes
FROM PATIENT AS p
JOIN VISIT AS v ON v.patient_id = p.patient_id
JOIN STAFF AS s ON s.staff_id = v.staff_id
ORDER BY p.last_name, p.first_name, v.visit_date DESC;

-- Q9. Most frequent diagnoses
SELECT diagnosis_name, diagnosis_code, diagnosis_count
FROM vw_diagnosis_frequency
ORDER BY diagnosis_count DESC, diagnosis_name
LIMIT 10;

-- Q10. Monthly payment totals by payment status
SELECT strftime('%Y-%m', payment_date) AS payment_month,
       payment_status, SUM(amount) AS amount_total,
       COUNT(*) AS payment_count
FROM PAYMENT
GROUP BY strftime('%Y-%m', payment_date), payment_status
ORDER BY payment_month, payment_status;

-- Q11. Revenue collected by payment method (Paid only)
SELECT payment_method, SUM(amount) AS collected_amount,
       COUNT(*) AS number_of_payments
FROM PAYMENT
WHERE payment_status = 'Paid'
GROUP BY payment_method
ORDER BY collected_amount DESC;

-- Q12. Most prescribed medicines
SELECT m.medicine_id, m.medicine_name, m.category,
       COUNT(pi.prescription_item_id) AS prescription_lines,
       SUM(pi.quantity) AS units_prescribed
FROM MEDICINE AS m
JOIN PRESCRIPTION_ITEM AS pi ON pi.medicine_id = m.medicine_id
GROUP BY m.medicine_id, m.medicine_name, m.category
ORDER BY units_prescribed DESC, m.medicine_name;

-- ============================================================
-- 6 ADVANCED REPORT QUERIES
-- At least Q13-Q16 use CTEs or window functions as requested by the guidance.
-- ============================================================

-- Q13. Rank staff by completed visits using a window function
WITH staff_visits AS (
    SELECT s.staff_id, s.first_name || ' ' || s.last_name AS staff_name,
           s.role, COUNT(v.visit_id) AS completed_visits
    FROM STAFF AS s
    LEFT JOIN VISIT AS v ON v.staff_id = s.staff_id
    GROUP BY s.staff_id, staff_name, s.role
)
SELECT staff_id, staff_name, role, completed_visits,
       RANK() OVER (ORDER BY completed_visits DESC) AS workload_rank
FROM staff_visits
ORDER BY workload_rank, staff_name;

-- Q14. Patients with no recorded visits (correlated NOT EXISTS)
SELECT p.patient_id, p.first_name, p.last_name, p.phone, p.email
FROM PATIENT AS p
WHERE NOT EXISTS (
    SELECT 1 FROM VISIT AS v WHERE v.patient_id = p.patient_id
)
ORDER BY p.last_name, p.first_name;

-- Q15. Appointment no-show rate by staff member
SELECT s.staff_id, s.first_name || ' ' || s.last_name AS staff_name,
       COUNT(a.appointment_id) AS total_appointments,
       SUM(CASE WHEN a.status = 'No-show' THEN 1 ELSE 0 END) AS no_show_count,
       ROUND(100.0 * SUM(CASE WHEN a.status = 'No-show' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(a.appointment_id), 0), 2) AS no_show_percent
FROM STAFF AS s
LEFT JOIN APPOINTMENT AS a ON a.staff_id = s.staff_id
GROUP BY s.staff_id, staff_name
ORDER BY no_show_percent DESC, total_appointments DESC;

-- Q16. Monthly paid revenue and month-over-month change
WITH monthly_paid AS (
    SELECT strftime('%Y-%m', payment_date) AS payment_month,
           SUM(amount) AS paid_revenue
    FROM PAYMENT
    WHERE payment_status = 'Paid'
    GROUP BY strftime('%Y-%m', payment_date)
)
SELECT payment_month, paid_revenue,
       LAG(paid_revenue) OVER (ORDER BY payment_month) AS prior_month_revenue,
       paid_revenue - LAG(paid_revenue) OVER (ORDER BY payment_month) AS change_from_prior_month
FROM monthly_paid
ORDER BY payment_month;

-- Q17. Latest visit for each patient (window function)
WITH ranked_visits AS (
    SELECT v.visit_id, v.patient_id, v.visit_date, v.staff_id, v.notes,
           ROW_NUMBER() OVER (
               PARTITION BY v.patient_id ORDER BY v.visit_date DESC, v.visit_id DESC
           ) AS visit_rank
    FROM VISIT AS v
)
SELECT p.patient_id, p.first_name || ' ' || p.last_name AS patient_name,
       rv.visit_id, rv.visit_date,
       s.first_name || ' ' || s.last_name AS clinician, rv.notes
FROM ranked_visits AS rv
JOIN PATIENT AS p ON p.patient_id = rv.patient_id
JOIN STAFF AS s ON s.staff_id = rv.staff_id
WHERE rv.visit_rank = 1
ORDER BY rv.visit_date DESC;

-- Q18. Medicines never prescribed (correlated NOT EXISTS)
SELECT m.medicine_id, m.medicine_name, m.category, m.stock_quantity
FROM MEDICINE AS m
WHERE NOT EXISTS (
    SELECT 1 FROM PRESCRIPTION_ITEM AS pi
    WHERE pi.medicine_id = m.medicine_id
)
ORDER BY m.medicine_name;

