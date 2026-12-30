"""SQLite prototype workflows for the local Community Health Clinic database."""
import logging
import sqlite3
from contextlib import contextmanager
from functools import wraps
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "database" / "Community_Health_Clinic_Fictional_Database.db"
LOG_PATH = ROOT / "docs" / "sqlite_application.log"
LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
logger = logging.getLogger("clinic.sqlite")
logger.setLevel(logging.INFO)
logger.propagate = False
if not logger.handlers:
    handler = logging.FileHandler(LOG_PATH, encoding="utf-8")
    handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
    logger.addHandler(handler)


def logged_operation(function):
    """Log operation name and non-sensitive result summary."""
    @wraps(function)
    def wrapped(*args, **kwargs):
        logger.info("operation_start name=%s", function.__name__)
        try:
            result = function(*args, **kwargs)
        except Exception as error:
            logger.exception("operation_failed name=%s error_type=%s",
                             function.__name__, type(error).__name__)
            raise
        summary = f"rows={len(result)}" if isinstance(result, list) else f"value={result}"
        logger.info("operation_complete name=%s %s", function.__name__, summary)
        return result
    return wrapped


@contextmanager
def _connect():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    try:
        with conn:
            yield conn
    finally:
        conn.close()


@logged_operation
def create_patient(first_name, last_name, date_of_birth, phone=None, email=None, address=None):
    with _connect() as conn:
        cursor = conn.execute("""INSERT INTO PATIENT(first_name,last_name,date_of_birth,phone,email,address)
          VALUES (?,?,?,?,?,?)""", (first_name,last_name,date_of_birth,phone,email,address))
        return cursor.lastrowid


@logged_operation
def search_patients(term):
    with _connect() as conn:
        rows = conn.execute("""SELECT patient_id,first_name,last_name,phone,email FROM PATIENT
          WHERE first_name LIKE ? OR last_name LIKE ? OR email LIKE ?
          ORDER BY last_name,first_name LIMIT 50""", (f"%{term}%",)*3).fetchall()
        return [dict(row) for row in rows]


@logged_operation
def update_patient_contact(patient_id, phone, email, address):
    with _connect() as conn:
        cursor = conn.execute("UPDATE PATIENT SET phone=?,email=?,address=? WHERE patient_id=?",
                              (phone,email,address,patient_id))
        return cursor.rowcount


@logged_operation
def schedule_appointment(patient_id, staff_id, appointment_date, appointment_time, reason):
    with _connect() as conn:
        cursor = conn.execute("""INSERT INTO APPOINTMENT(patient_id,staff_id,appointment_date,
          appointment_time,reason,status) VALUES (?,?,?,?,?,'Scheduled')""",
                              (patient_id,staff_id,appointment_date,appointment_time,reason))
        return cursor.lastrowid


@logged_operation
def record_visit_payment(appointment_id, amount, method, status="Paid"):
    """Create a missing visit, complete the appointment and add payment in one transaction."""
    with _connect() as conn:
        visit = conn.execute("SELECT visit_id FROM VISIT WHERE appointment_id=?",(appointment_id,)).fetchone()
        if visit is None:
            appt = conn.execute("SELECT patient_id,staff_id,appointment_date FROM APPOINTMENT WHERE appointment_id=?",
                                (appointment_id,)).fetchone()
            if appt is None:
                raise ValueError("Appointment not found")
            visit_id = conn.execute("""INSERT INTO VISIT(appointment_id,patient_id,staff_id,visit_date)
              VALUES (?,?,?,?)""",(appointment_id,appt["patient_id"],appt["staff_id"],appt["appointment_date"])).lastrowid
        else:
            visit_id = visit["visit_id"]
        conn.execute("UPDATE APPOINTMENT SET status='Completed' WHERE appointment_id=?",(appointment_id,))
        payment_id = conn.execute("""INSERT INTO PAYMENT(visit_id,payment_date,amount,payment_method,payment_status)
          VALUES (?,date('now'),?,?,?)""",(visit_id,amount,method,status)).lastrowid
        return payment_id


@logged_operation
def appointment_report(start_date, end_date):
    with _connect() as conn:
        rows = conn.execute("""SELECT appointment_id,appointment_date,appointment_time,patient_name,
          staff_name,reason,status FROM vw_appointment_details
          WHERE appointment_date BETWEEN ? AND ? ORDER BY appointment_date,appointment_time""",
          (start_date,end_date)).fetchall()
        return [dict(row) for row in rows]
