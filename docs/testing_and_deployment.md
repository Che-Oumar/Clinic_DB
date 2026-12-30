# Testing and Supabase Deployment Record

This file is a test plan and evidence template. Blank evidence fields are not test results.

## Local / database test plan

| ID | Area | Check | Expected result | Evidence to record | Status |
|---|---|---|---|---|---|
| B-01 | Rebuild | Apply the PostgreSQL rebuild twice to an empty local cluster | Both runs succeed and restore all sample rows | `postgresql_validation_log.txt` | Passed locally |
| I-01 | Integrity | Insert appointment with missing patient/staff | Foreign-key rejection | `postgresql_validation_log.txt` | Passed locally |
| I-02 | Integrity | Duplicate staff/date/time appointment | Unique constraint rejection | `postgresql_validation_log.txt` | Passed locally |
| I-03 | Integrity | Invalid staff role/status and negative medicine price/payment amount | CHECK rejection | `sqlite_validation_log.txt` and `postgresql_validation_log.txt` | Passed locally |
| I-04 | Integrity | Duplicate visit-diagnosis pair | Unique constraint rejection | `postgresql_validation_log.txt` | Passed locally |
| T-01 | Transaction | Insert prescription item and test stock behavior | Stock decrements on success; insufficient stock is rejected | `postgresql_validation_log.txt` | Passed locally |
| T-02 | Transaction | Change appointment and add payment | Commit and rollback paths both verified | `sqlite_validation_log.txt` and `postgresql_validation_log.txt` | Passed locally |
| A-01 | Automation | Insert item with sufficient stock | Stock decreases by item quantity | `postgresql_validation_log.txt` | Passed locally |
| A-02 | Automation | Insert item exceeding stock | Rejected by trigger | `postgresql_validation_log.txt` | Passed locally |
| Q-01 | Reporting | Execute all 18 reports against SQLite and PostgreSQL | All reports complete | `query_execution_log.txt` and `postgresql_validation_log.txt` | Passed locally |
| P-01 | Python | SQLite patient create/search/update | New ID, matching patient, and one updated row | `sqlite_validation_log.txt` and `sqlite_application.log` | Passed locally |
| P-02 | Python | SQLite appointment and visit/payment workflow | Appointment, visit, and payment linked correctly | `sqlite_validation_log.txt` and `sqlite_application.log` | Passed locally |
| P-03 | Python | PostgreSQL app against the hosted project | Hosted create/search/update and appointment/payment/report workflows complete | Application log and safe screenshots | Blocked: Python connection check ran; Supabase rejected the configured login for user postgres. Correct DATABASE_URL before workflow tests. |
| S-01 | Security | Patient, pharmacist, and receptionist policy comparison in local PostgreSQL | Patient sees own patient row; staff access differs by role | `postgresql_validation_log.txt` (test JWT stub) | Passed locally |
| S-02 | Security | Repeat role comparison with Supabase Auth test accounts | Live RLS matches intended role access | Supabase SQL results/screenshots | Not run: project access required |

## Logging

The SQLite report runner records SQL, returned rows and errors in `query_execution_log.txt`, with underscore separators. Local SQLite checks are recorded in `sqlite_validation_log.txt`; local PostgreSQL schema, data, constraint, trigger, transaction, policy-stub, and report checks are recorded in `postgresql_validation_log.txt`. The SQLite and PostgreSQL Python modules each write operation start, completion summaries and exceptions to separate application logs. Patient field values are not written to those application logs.

The Python `--check-connection` command is implemented and was run against the DATABASE_URL in `.env`. The Supabase pooler resolved, but rejected the configured login for user `postgres`; no database workflow ran against the hosted project. Update `.env` using the current connection string from the Supabase project settings, then rerun the check and hosted workflows. Do not share or commit the connection string. Local PostgreSQL SQL checks used PostgreSQL 19 with a small `auth.jwt()` stub, so they validate SQL and policy predicates but do not count as Supabase account evidence.

## Supabase deployment checklist

1. Create a Supabase project and apply `database/PostgreSQL/postgres_rebuild.sql` to an empty project.
2. Verify all ten tables, keys, checks, four views, four functions and two triggers using catalog queries.
3. Confirm RLS is enabled on all Data API tables. Create test identities with server-controlled `app_metadata` claims for a patient and at least two clinic roles.
4. Test anonymous access (denied), patient access (own row only), receptionist scheduling access and a contrasting role with no appointment write permission.
5. Configure a private `DATABASE_URL` environment variable for the Python process; do not paste a secret into source files, logs, screenshots or submission artifacts.
6. Run the Python workflows against fictional records and save genuine outputs/screenshots.
7. Capture schema/relationship, policy and query-result evidence. Record project date, tester and outcome below.

## Evidence record

- Supabase project/reference (non-secret): ____________________
- Deployment date and tester: ____________________
- Schema and object verification result: ____________________
- RLS patient self-read result: ____________________
- RLS staff role comparison result: ____________________
- Python connectivity and workflow result: ____________________
- Evidence file names: ____________________

## Known limitations

A Supabase DATABASE_URL is configured locally, but the read-only connection check was rejected by the server for the configured `postgres` login. Deployment and live Supabase role behavior remain unverified until the team installs the current valid connection string and verifies test accounts. Local role-policy checks used a minimal `auth.jwt()` test stub and are not Supabase deployment evidence. RLS policies depend on server-managed JWT `app_metadata` and require live testing. The PostgreSQL schema is derived from the supplied SQLite prototype; validate it against the target Supabase PostgreSQL version before final submission.

