"""PostgreSQL clinic integration layer. Reads DATABASE_URL from the environment."""
import logging
import os
from contextlib import contextmanager
from functools import wraps
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")
LOG_PATH = ROOT / "docs" / "application.log"
LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
logger = logging.getLogger("clinic.postgres")
logger.setLevel(logging.INFO)
logger.propagate = False
if not logger.handlers:
    handler = logging.FileHandler(LOG_PATH, encoding="utf-8")
    handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
    logger.addHandler(handler)


def _result_summary(result):
    if isinstance(result, list):
        return f"rows={len(result)}"
    if isinstance(result, int):
        return f"value={result}"
    return "completed"


def logged_operation(function):
    """Log operation names and safe result summaries without logging patient details."""
    @wraps(function)
    def wrapped(*args, **kwargs):
        logger.info("operation_start name=%s", function.__name__)
        try:
            result = function(*args, **kwargs)
        except Exception as error:
            logger.exception("operation_failed name=%s error_type=%s",
                             function.__name__, type(error).__name__)
            raise
        logger.info("operation_complete name=%s %s", function.__name__, _result_summary(result))
        return result
    return wrapped


@contextmanager
def connection():
    url = os.environ.get("DATABASE_URL")
    if not url:
        raise RuntimeError("Set DATABASE_URL using your private Supabase connection string.")
    with psycopg.connect(url, sslmode="require", row_factory=dict_row) as conn:
        yield conn


@logged_operation
def check_connection():
    """Verify the configured PostgreSQL/Supabase connection without changing data."""
    with connection() as conn:
        return conn.execute("""SELECT current_database() AS database_name,
            current_user AS database_role, current_setting('server_version') AS server_version""").fetchone()


@logged_operation
def create_patient(first_name, last_name, date_of_birth, phone=None, email=None, address=None):
    with connection() as conn:
        return conn.execute("""INSERT INTO patient(first_name,last_name,date_of_birth,phone,email,address)
          VALUES (%s,%s,%s::date,%s,%s,%s) RETURNING patient_id""",
          (first_name,last_name,date_of_birth,phone,email,address)).fetchone()["patient_id"]


@logged_operation
def search_patients(term):
    with connection() as conn:
        return conn.execute("""SELECT patient_id,first_name,last_name,phone,email FROM patient
          WHERE first_name ILIKE %s OR last_name ILIKE %s OR email ILIKE %s
          ORDER BY last_name,first_name LIMIT 50""", (f"%{term}%",)*3).fetchall()


@logged_operation
def update_patient_contact(patient_id, phone, email, address):
    with connection() as conn:
        return conn.execute("""UPDATE patient SET phone=%s,email=%s,address=%s WHERE patient_id=%s""",
                            (phone,email,address,patient_id)).rowcount


@logged_operation
def schedule_appointment(patient_id, staff_id, appointment_date, appointment_time, reason):
    with connection() as conn:
        return conn.execute("""INSERT INTO appointment(patient_id,staff_id,appointment_date,
          appointment_time,reason,status) VALUES (%s,%s,%s::date,%s::time,%s,'Scheduled')
          RETURNING appointment_id""",(patient_id,staff_id,appointment_date,appointment_time,reason)).fetchone()["appointment_id"]


@logged_operation
def record_visit_payment(appointment_id, amount, method, status="Paid"):
    """Create the visit if absent, then update appointment and payment atomically."""
    with connection() as conn:
        visit = conn.execute("SELECT visit_id FROM visit WHERE appointment_id=%s",(appointment_id,)).fetchone()
        if visit is None:
            appt=conn.execute("SELECT patient_id,staff_id,appointment_date FROM appointment WHERE appointment_id=%s",(appointment_id,)).fetchone()
            if appt is None:
                raise ValueError("Appointment not found")
            visit_id=conn.execute("""INSERT INTO visit(appointment_id,patient_id,staff_id,visit_date)
              VALUES (%s,%s,%s,%s) RETURNING visit_id""",(appointment_id,appt["patient_id"],appt["staff_id"],appt["appointment_date"])).fetchone()["visit_id"]
        else:
            visit_id=visit["visit_id"]
        conn.execute("UPDATE appointment SET status='Completed' WHERE appointment_id=%s",(appointment_id,))
        return conn.execute("SELECT record_payment(%s,CURRENT_DATE,%s,%s,%s) AS payment_id",
                            (visit_id,amount,method,status)).fetchone()["payment_id"]


@logged_operation
def appointment_report(start_date, end_date):
    with connection() as conn:
        return conn.execute("""SELECT appointment_id,appointment_date,appointment_time,patient_name,
          staff_name,reason,status FROM vw_appointment_details
          WHERE appointment_date BETWEEN %s::date AND %s::date ORDER BY appointment_date,appointment_time""",
          (start_date,end_date)).fetchall()


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Community Health Clinic PostgreSQL app")
    parser.add_argument("--check-connection", action="store_true",
                        help="check the DATABASE_URL connection without changing data")
    args = parser.parse_args()
    if not args.check_connection:
        parser.error("use --check-connection to verify the configured PostgreSQL connection")
    try:
        details = check_connection()
    except Exception:
        print("PostgreSQL connection failed. Check DATABASE_URL; details are in docs/application.log.")
        raise SystemExit(1)
    print("PostgreSQL connection successful.")
    print("Database: {database_name}; role: {database_role}; server: {server_version}".format(**details))
