import shutil
import sqlite3
import tempfile
import unittest
from pathlib import Path

from src import sqlite_app
from src.run_queries import split_sql_file

ROOT = Path(__file__).resolve().parents[1]
SOURCE_DB = ROOT / "database" / "Community_Health_Clinic_Fictional_Database.db"
REPORTS_SQL = ROOT / "database" / "Clinic_Management_Reports.sql"


class ClinicSQLiteTests(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(prefix="clinic_sqlite_test_")
        self.db_path = Path(self.temp_dir.name) / "clinic_test.db"
        shutil.copy2(SOURCE_DB, self.db_path)
        self.original_db_path = sqlite_app.DB_PATH
        sqlite_app.DB_PATH = self.db_path

    def tearDown(self):
        sqlite_app.DB_PATH = self.original_db_path
        self.temp_dir.cleanup()

    def test_seed_data_and_query_inventory(self):
        conn = sqlite3.connect(self.db_path)
        try:
            total = sum(conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
                        for table in ("PATIENT", "STAFF", "MEDICINE", "APPOINTMENT", "VISIT",
                                      "DIAGNOSIS", "VISIT_DIAGNOSIS", "PRESCRIPTION",
                                      "PRESCRIPTION_ITEM", "PAYMENT"))
        finally:
            conn.close()
        self.assertGreaterEqual(total, 200)
        statements = split_sql_file(REPORTS_SQL.read_text(encoding="utf-8"))
        self.assertEqual(22, len(statements))  # Four view definitions and 18 reports.

    def test_foreign_key_and_check_constraints_reject_invalid_rows(self):
        conn = sqlite3.connect(self.db_path)
        conn.execute("PRAGMA foreign_keys = ON")
        with self.assertRaises(sqlite3.IntegrityError):
            conn.execute("""INSERT INTO APPOINTMENT(patient_id,staff_id,appointment_date,
              appointment_time,reason,status) VALUES (999999,1,'2099-01-01','08:00','test','Scheduled')""")
        conn.rollback()
        with self.assertRaises(sqlite3.IntegrityError):
            conn.execute("INSERT INTO STAFF(first_name,last_name,role,email) VALUES ('Test','Role','Invalid','test-role@example.com')")
        conn.close()

    def test_duplicate_staff_appointment_slot_is_rejected(self):
        conn = sqlite3.connect(self.db_path)
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("INSERT INTO APPOINTMENT(patient_id,staff_id,appointment_date,appointment_time,reason,status) VALUES (1,1,'2099-06-01','08:00','first','Scheduled')")
        with self.assertRaises(sqlite3.IntegrityError):
            conn.execute("INSERT INTO APPOINTMENT(patient_id,staff_id,appointment_date,appointment_time,reason,status) VALUES (2,1,'2099-06-01','08:00','duplicate','Scheduled')")
        conn.close()

    def test_python_patient_create_search_update(self):
        patient_id = sqlite_app.create_patient("Review", "Workflow", "1999-02-03", "555-9999", "review.workflow@example.test", "Test address")
        found = sqlite_app.search_patients("review.workflow@example.test")
        self.assertEqual(patient_id, found[0]["patient_id"])
        self.assertEqual(1, sqlite_app.update_patient_contact(patient_id, "555-9988", "review.workflow@example.test", "Updated test address"))
        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute("SELECT phone,address FROM PATIENT WHERE patient_id=?", (patient_id,)).fetchone()
        finally:
            conn.close()
        self.assertEqual(("555-9988", "Updated test address"), row)

    def test_python_appointment_payment_workflow(self):
        appointment_id = sqlite_app.schedule_appointment(1, 1, "2099-07-01", "08:30", "Automated workflow review")
        payment_id = sqlite_app.record_visit_payment(appointment_id, 25.00, "Cash", "Paid")
        self.assertGreater(payment_id, 0)
        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute("""SELECT a.status,COUNT(p.payment_id) FROM APPOINTMENT a
              JOIN VISIT v USING(appointment_id) JOIN PAYMENT p USING(visit_id)
              WHERE a.appointment_id=? GROUP BY a.status""", (appointment_id,)).fetchone()
        finally:
            conn.close()
        self.assertEqual(("Completed", 1), row)

    def test_multistep_transaction_rolls_back_as_a_unit(self):
        conn = sqlite3.connect(self.db_path)
        conn.execute("PRAGMA foreign_keys = ON")
        before_status = conn.execute("SELECT status FROM APPOINTMENT WHERE appointment_id=11").fetchone()[0]
        before_payments = conn.execute("SELECT COUNT(*) FROM PAYMENT WHERE visit_id=(SELECT visit_id FROM VISIT WHERE appointment_id=11)").fetchone()[0]
        conn.execute("BEGIN")
        conn.execute("UPDATE APPOINTMENT SET status='Completed' WHERE appointment_id=11")
        conn.execute("INSERT INTO PAYMENT(visit_id,payment_date,amount,payment_method,payment_status) SELECT visit_id,'2099-01-01',1,'Cash','Paid' FROM VISIT WHERE appointment_id=11")
        conn.rollback()
        after_status = conn.execute("SELECT status FROM APPOINTMENT WHERE appointment_id=11").fetchone()[0]
        after_payments = conn.execute("SELECT COUNT(*) FROM PAYMENT WHERE visit_id=(SELECT visit_id FROM VISIT WHERE appointment_id=11)").fetchone()[0]
        conn.close()
        self.assertEqual(before_status, after_status)
        self.assertEqual(before_payments, after_payments)


if __name__ == "__main__":
    unittest.main(verbosity=2)
