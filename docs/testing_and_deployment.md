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
| P-03 | Python | PostgreSQL app against the hosted project | Hosted create/search/update and appointment/payment/report workflows complete | `application.log`; safe screenshots still needed | Connection and appointment report passed (240 rows); create/search/update/payment workflows remain to be run. |
| S-01 | Security | Patient, pharmacist, and receptionist policy comparison in local PostgreSQL | Patient sees own patient row; staff access differs by role | `postgresql_validation_log.txt` (test JWT stub) | Passed locally |
| S-02 | Security | Compare live patient and pharmacist role claims against RLS | Patient sees own row; pharmacist sees medicine but not appointments | `supabase_live_validation_log.txt`; actual Auth-account test remains outstanding | Live role-claim checks passed; real Supabase Auth accounts not tested |

## Logging

The SQLite report runner records SQL, returned rows and errors in `query_execution_log.txt`, with underscore separators. Local SQLite checks are recorded in `sqlite_validation_log.txt`; local PostgreSQL schema, data, constraint, trigger, transaction, policy-stub, and report checks are recorded in `postgresql_validation_log.txt`. The SQLite and PostgreSQL Python modules each write operation start, completion summaries and exceptions to separate application logs. Patient field values are not written to those application logs.

The Python `--check-connection` command succeeded against the DATABASE_URL in `.env`; it connected to Supabase PostgreSQL 17.12 as the `postgres` database role. The hosted Python appointment report also ran successfully and returned 240 rows. That role has `BYPASSRLS`, so direct psycopg workflows are trusted-server operations and do not demonstrate per-user RLS enforcement. Read-only live catalog queries found RLS enabled on all ten project tables and eleven policies. With `SET ROLE authenticated` and controlled test claims, the patient claim saw one patient row and zero appointment rows; the pharmacist claim saw ten medicine rows and zero appointment rows. See `supabase_live_validation_log.txt`. These claim checks did not use real Supabase Auth accounts. Hosted Python CRUD, payment workflows, and screenshots still need testing. Local PostgreSQL SQL checks used PostgreSQL 19 with a small `auth.jwt()` stub and remain separate from live evidence.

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
- Schema and object verification result: Live catalog check found ten project tables; RLS enabled on all ten; eleven policies. Additional object verification remains to be recorded.
- RLS patient self-read result: Live patient claim test saw one patient row and zero appointment rows.
- RLS staff role comparison result: Live pharmacist claim test saw ten medicine rows and zero appointment rows. Real Auth accounts remain untested.
- Python connectivity and workflow result: Python connection check passed; hosted CRUD/payment/report workflows remain untested.
- Evidence file names: `supabase_live_validation_log.txt`, `application.log`.

## Known limitations

The live database connection and RLS policy checks have passed using controlled role claims, but real Supabase Auth accounts and hosted Python workflows remain untested. The direct Python database role has `BYPASSRLS`, so do not present its workflow as user-scoped RLS evidence. Local PostgreSQL role-policy checks used a minimal `auth.jwt()` test stub and are separate from live evidence. RLS policies depend on server-managed JWT `app_metadata`; verify them with real Auth accounts before submission. The PostgreSQL schema is derived from the supplied SQLite prototype; validate all required objects and sample counts against the target Supabase project before final submission.

