# Community Health Clinic Database Project

## The problem
The clinic needs linked records for patients, staff, appointments, visits, diagnoses, prescriptions, medicines, and payments. This database reduces repeated entry, protects data quality, and supports clinic operations and reporting. All records are fictional.

## Database
The database has ten related tables: PATIENT, STAFF, APPOINTMENT, VISIT, DIAGNOSIS, VISIT_DIAGNOSIS, MEDICINE, PRESCRIPTION, PRESCRIPTION_ITEM, and PAYMENT. The ERD is in `docs/erd.md`, the column-level dictionary is in `docs/data_dictionary.md`, and business rules and normalization are in `docs/submission_report.md`.

## Technology

Python, SQLite, PostgreSQL, Supabase, psycopg, and python-dotenv.

## What it does

- Patient records: create, search, and update contact information
- Appointment scheduling: assign a patient and staff member to an available time slot
- Clinical records: link appointments to visits and visits to diagnoses
- Prescriptions and inventory: record prescribed medicine and automatically reject or reduce stock
- Payments: record visit payments and report payment totals
- Reporting: provide 18 business queries and four reusable views
- Security: apply Supabase Row Level Security (RLS) policies for patients and clinic staff

## Role-based access

- Patient: read only their own patient record
- Receptionist: manage patient and appointment records and payment records
- Doctor: access patient, appointment, visit, diagnosis, medicine, and prescription workflows
- Nurse: access patient, appointment, visit, and diagnosis workflows
- Pharmacist: access medicine and prescription workflows
- Administrator: manage all clinic modules

The SQL policies use lowercase `clinic_role` claims: `receptionist`, `doctor`, `nurse`, `pharmacist`, or `admin`. Patient self-read uses the `patient_id` claim. Set these values in Supabase `app_metadata` from a trusted administrative process; users must not set their own access claims.

The current psycopg app connects with the `postgres` database role from the private `DATABASE_URL`. That role has `BYPASSRLS`, so this is a trusted server-side workflow and does not enforce per-user RLS. Never expose `.env` or this connection to a client. Real user-facing role checks must use Supabase Auth/JWT-backed access.

## Setup

Run commands from the project folder.

1. Install Python 3.10 or later, then run `pip install -r requirements.txt`.
2. Copy `.env.example` to `.env` and set `DATABASE_URL` to the private PostgreSQL connection string. `.env` is ignored by Git. Never submit it or place a service-role key in an application.
3. Use `src/sqlite_app.py` for local SQLite workflows or `src/clinic_app.py` for PostgreSQL workflows.
4. Start the interactive PostgreSQL/Supabase terminal with `python -m src.clinic_terminal`.
5. Check the configured Supabase connection without opening the menu with `python -m src.clinic_app --check-connection`.
6. Run SQLite reports with `python src/run_queries.py`.

## Interactive PostgreSQL terminal

Run this command from the project root:

```powershell
python -m src.clinic_terminal
```

The menu offers patient search and creation, contact updates, appointment scheduling, visit/payment recording, and appointment reports. Enter `0` to exit. Use fictional demo data. The terminal reads `DATABASE_URL` from `.env` and requires TLS.

For direct Python prompt use, start:

```powershell
python -i -c "from src import clinic_app"
```

At the `>>>` prompt, for example:

```python
clinic_app.check_connection()
clinic_app.search_patients("Amara")
clinic_app.appointment_report("2025-01-01", "2025-12-31")
```

The PostgreSQL app currently connects as the `postgres` database role, which has `BYPASSRLS`. Keep this trusted terminal/backend server-side and do not expose its connection string to users. Real user-scoped RLS must be accessed and tested through Supabase Auth/JWT-backed requests.

## Build the database (Supabase SQL Editor)

Run `database/PostgreSQL/postgres_rebuild.sql` on an empty or disposable project. It drops and recreates the project tables, so it must not be used where existing project data must be retained.

The matching ordered instructions are also in `database/PostgreSQL/Postgres_order.txt`. For modular setup, run these files in order:

1. `database/PostgreSQL/schema.sql`
2. `database/PostgreSQL/seed_data.sql`
3. `database/PostgreSQL/functions.sql`
4. `database/PostgreSQL/triggers.sql`
5. `database/PostgreSQL/views.sql`
6. `database/PostgreSQL/supabase_security.sql`

Install the data before the triggers so loading the fictional sample rows does not reduce the sample inventory a second time. Use `database/PostgreSQL/postgres_reports.sql` for PostgreSQL reports and `database/PostgreSQL/transaction_demo.sql` on a disposable database for transaction demonstrations.

## Login accounts
Create Supabase Auth users for the roles being tested. Set server-managed metadata for each test account. Example patient metadata:

```json
{"patient_id": 1}
```

Example doctor metadata:

```json
{"clinic_role": "doctor"}
```

Use contrasting accounts, such as a patient and a pharmacist or receptionist, to verify that policies produce different results. Record genuine results in `docs/testing_and_deployment.md`. Do not put passwords, keys, or tokens in project files.

## Business rules
1. `patient_id` and `staff_id` uniquely identify patients and staff.
2. Every appointment references one existing patient and one existing staff member.
3. A staff member cannot have two appointments at the same date and time.
4. Appointments require a date, time, reason, and status. Status is `Scheduled`, `Completed`, `Cancelled`, or `No-show`.
5. An appointment may have no visit or one visit. `VISIT.appointment_id` is unique.
6. Each visit references one appointment, patient, and staff member and has a visit date.
7. Visits and diagnoses have a many-to-many relationship; a visit-diagnosis pair cannot repeat.
8. A visit may have multiple prescriptions. Each prescription references one visit and one staff member.
9. Prescriptions and medicines have a many-to-many relationship through PRESCRIPTION_ITEM; a medicine appears at most once per prescription.
10. Each payment references one visit; a visit may have multiple payments.
11. Patient email is unique when supplied. Staff email, diagnosis name and code, and medicine name are required to be unique.
12. Staff role is limited to `Doctor`, `Nurse`, `Receptionist`, or `Pharmacist`.
13. Medicine price, medicine stock, and payment amount cannot be negative. Prescription duration and quantity must be positive.
14. Payment method is `Cash`, `Card`, or `Insurance`; payment status is `Paid`, `Pending`, or `Waived`.
15. The PostgreSQL trigger rejects a prescription item when stock is insufficient and decreases stock after a valid insert.

## Testing
Run local SQLite tests:

```powershell
python -m unittest discover -s tests -t . -v
```

Run the SQLite query log:

```powershell
python src/run_queries.py
```

Run local PostgreSQL validation (requires PostgreSQL 19 binaries):

```powershell
.\tests\run_postgresql_validation.ps1
```

The query runner writes SQL, results, and errors to `docs/query_execution_log.txt`; its separator lines use underscores. SQLite workflow summaries and errors go to `docs/sqlite_application.log`, and PostgreSQL workflow summaries/errors go to `docs/application.log`. Application logs omit patient field values. Local validation results are in `docs/sqlite_validation_log.txt` and `docs/postgresql_validation_log.txt`. The local PostgreSQL policy checks use a test JWT stub; live Supabase tests are still required.

## Folders
- `database/PostgreSQL/` - PostgreSQL rebuild, schema, data, functions, triggers, views, security, reports, and transaction scripts
- `database/SQLite/` - SQLite prototype, rebuild scripts, CRUD examples, reports, and transaction examples
- `src/` - SQLite workflows, PostgreSQL/Supabase workflows, interactive terminal, and report query runner
- `tests/` - automated SQLite checks and PostgreSQL validation scripts
- `docs/` - ERD, dictionary, source guidance, project reports, logs, deployment record, and editable report draft


## Contributions
The lecturer approved this six-person group:

- Aidan Francis - 500001289
- Joshua Langford - 500001773
- Melissa Knight - 500000537
- Che-Oumar Weston - 500001890
- Jahiem Dazzel - student ID to add
- Trevern Lamontagne - 500002227

Record role assignments, each member's actual work, cross-role rotation, and the two integration reviews in `docs/team_records.md`. Do not invent dates or evidence. Submit confidential peer evaluations separately.

## Documentation and Evidence
- `docs/submission_report.md` - project design and implementation summary
- `docs/Group_Project_Report_Draft.txt` - plain-text working report draft
- `docs/erd.md` - ERD source
- `docs/data_dictionary.md` - PostgreSQL column types, keys, and constraints
- `docs/testing_and_deployment.md` - test plan and cloud evidence checklist
- `docs/query_execution_log.txt` - SQLite query results
- `docs/sqlite_validation_log.txt` and `docs/postgresql_validation_log.txt` - local test results
- `docs/supabase_live_validation_log.txt` - live RLS/catalog and role-claim checks
- `docs/sqlite_application.log` and `docs/application.log` - Python workflow logs created when those workflows run
- `docs/project_report_draft.docx` - editable Word report with screenshot evidence spaces

## SQLite Prototype
The included prototype is `database/SQLite/clinic.db`. Rebuild the schema and supplied sample data from empty with `database/SQLite/sqlite_rebuild_with_data.sql`. SQLite is the local prototype; PostgreSQL/Supabase is the final deployment stage.

## AI Declaration
OpenAI Codex was used to organize project requirements and prepare code and documentation drafts. The group should add representative prompts, describe its own verification, and cite any additional source material or libraries it consulted.

## Additional implementation and submission notes
- PostgreSQL sample data is derived from the SQLite project and contains 1,157 fictional rows, including edge cases for low-stock, no-visit, unprescribed-medicine, and upcoming-appointment reports.
- All 18 SQLite and all 18 PostgreSQL reports ran locally; the consolidated PostgreSQL rebuild was run twice successfully.
- Six SQLite workflow/integrity tests and 17 PostgreSQL smoke checks passed locally.
- Live Supabase deployment, real Supabase role behavior, hosted Python workflows, screenshots, and team contribution evidence still need to be completed and recorded.












