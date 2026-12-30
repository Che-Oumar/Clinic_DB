# Community Health Clinic Database - Project Report

## 1. Problem, scope and users

A community clinic needs consistent records for people, staff, appointments, completed visits, diagnoses, prescriptions, medicine stock and payments. This relational system links those modules through primary and foreign keys, uniqueness rules and domain checks. It supports front desk scheduling, clinical documentation, medicine review and operational/financial reporting. All supplied records are fictional.

Primary users are receptionists, doctors, nurses, pharmacists and administrators/accounts staff. The database role model is specified in the security section; actual user accounts and claims must be configured in Supabase before deployment.

## 2. Modules and business rules

The ten tables are PATIENT, STAFF, APPOINTMENT, VISIT, DIAGNOSIS, VISIT_DIAGNOSIS, MEDICINE, PRESCRIPTION, PRESCRIPTION_ITEM and PAYMENT. The complete ERD is in [erd.md](erd.md); column-level types and constraints are declared in the SQLite and PostgreSQL rebuild scripts.

1. Each patient and staff member has a unique primary identifier.
2. Each appointment references exactly one patient and one staff member.
3. A staff member cannot have two appointments at the same date and time.
4. Appointment date, time, reason and status are required; status is one of Scheduled, Completed, Cancelled or No-show.
5. An appointment may have zero or one visit; each visit refers to one appointment.
6. A visit references one patient, one staff member and a visit date.
7. Visits and diagnoses are many-to-many; a visit-diagnosis pair can occur only once.
8. A visit may have multiple prescriptions; each prescription references a visit and prescribing staff member.
9. A prescription may contain multiple medicines; a medicine may occur on many prescriptions, but once per prescription.
10. A payment references one visit, and a visit may have multiple payments.
11. Patient email, staff email, diagnosis name/code and medicine name are unique where supplied/required.
12. Staff role is restricted to Doctor, Nurse, Receptionist or Pharmacist.
13. Medicine price and stock and payment amount cannot be negative; prescription duration and quantity must be positive.
14. Payment method is Cash, Card or Insurance; payment status is Paid, Pending or Waived.
15. Prescription item insertion must not exceed available medicine stock; the PostgreSQL trigger rejects insufficient stock and decrements inventory on successful insertion.

## 3. Design and normalization

The design has ten relations and 1,154 currently supplied fictional rows (60 patients, 10 staff, 10 medicines, 240 appointments, 190 visits, 10 diagnoses, 190 visit-diagnosis links, 127 prescriptions, 127 prescription items and 190 payments). The original SQLite database is the prototype.

Each relation has an atomic row identifier and scalar fields (1NF). Attributes dependent on composite associations are stored on the relevant link relation, avoiding partial dependencies (2NF). Patient, staff, medicine and diagnosis descriptions are kept in their own relations; visit, appointment, prescription and payment facts reference them by keys, avoiding transitive descriptive dependencies (3NF). `VISIT` retains patient and staff foreign keys because those are part of the supplied schema; they should match the linked appointment and can be reviewed as a consistency rule in a future revision. No claim of BCNF beyond the reviewed functional dependencies is made.

## 4. Integrity, reports and automation

Both implementations define primary/foreign keys, required fields, unique constraints, defaults, domain checks and appointment slot uniqueness. SQLite has four reusable report views and 18 documented query examples: six basic/intermediate, six join/aggregate and six advanced, including CTEs, `NOT EXISTS`, `RANK`, `LAG` and `ROW_NUMBER`.

The PostgreSQL rebuild provides four functions, including `record_payment`, and two inventory triggers (before-insert stock validation and after-insert stock decrement). See `database/PostgreSQL/transaction_demo.sql` for prescription dispensing and combined appointment/payment transactions. The SQLite transaction examples are in `database/SQLite/transactions.sql`.

## 5. Python integration

`src/clinic_app.py` provides six database functions: patient create, patient search, contact update, appointment scheduling, atomic visit/payment processing and appointment reporting. It uses psycopg and reads `DATABASE_URL` from the environment. The package contains an `.env.example` with a variable name only. No real credentials are stored.

## 6. Security model

The PostgreSQL script enables RLS on all ten tables. Anonymous access receives no policy. Authenticated patients can read their own PATIENT row based on a server-controlled `app_metadata.patient_id`; staff claims provide module-specific access: reception/admin can manage payments, clinicians/admin can manage visits and diagnoses, and clinicians/pharmacy/admin can manage medicine and prescription records. Appointment writes are limited to receptionist/clinical/admin claims. Supabase `app_metadata` must be provisioned by a trusted server; users must not set their own authorization claims. Policies need a live role test before being treated as deployed evidence. The policies are a starter access model and should receive a privacy review before any non-fictional use.

## 7. Testing, limitations and evidence status

Local SQLite and PostgreSQL validation passed for the checks recorded in [testing_and_deployment.md](testing_and_deployment.md). The Python connection check succeeds against the configured Supabase database, and the hosted appointment report returned 240 rows. Live catalog inspection found RLS enabled on ten project tables with eleven policies; controlled patient and pharmacist role-claim checks passed. These checks did not use real Supabase Auth accounts. The Python psycopg connection uses the `postgres` role, which has `BYPASSRLS`, and must remain a trusted server-side connection; it does not enforce per-user RLS. Hosted Python CRUD and payment workflows remain untested. Live evidence is recorded in `supabase_live_validation_log.txt`; local PostgreSQL verification used a separate test `auth.jwt()` stub and is documented in `postgresql_validation_log.txt`. The lecturer approved the six-person group. Team contributions, integration-review records, peer evaluations and demonstration evidence must be completed by the actual group. No fabricated evidence is included.

## 8. AI and source disclosure

The supplied project PDFs and local SQLite files were used as project inputs. This completion work used OpenAI Codex to organize requirements, create supporting SQL/Python/documentation artifacts and inspect local schema/data. The SQL and app artifacts should be reviewed by all group members and verified against the live target before submission. SQLite, PostgreSQL, Supabase and psycopg documentation should be cited in the final academic submission if consulted by the team.


