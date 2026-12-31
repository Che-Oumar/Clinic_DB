#Role-checked clinic workflows using the authenticated Supabase client.
import logging
import os
from datetime import date
from functools import wraps
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv

from . import db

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


def logged_operation(function):
    #Log operation names and result summaries without patient details
    @wraps(function)
    def wrapped(*args, **kwargs):
        logger.info("operation_start name=%s", function.__name__)
        try:
            result = function(*args, **kwargs)
        except Exception as error:
            logger.exception("operation_failed name=%s error_type=%s",
                             function.__name__, type(error).__name__)
            raise
        summary = f"rows={len(result)}" if isinstance(result, list) else "completed"
        logger.info("operation_complete name=%s %s", function.__name__, summary)
        return result
    return wrapped


def login(email, password):
    return db.login(email, password)


def logout():
    db.logout()


def get_role():
    return db.get_role()


def _client():
    db.get_role()
    return db.get_client()


@logged_operation
def check_connection():
    #Check the private PostgreSQL connection for deployment 
    url = os.environ.get("DATABASE_URL")
    if not url:
        raise RuntimeError("Set DATABASE_URL using your private Supabase connection string.")
    with psycopg.connect(url, sslmode="require", row_factory=dict_row) as conn:
        return conn.execute("""SELECT current_database() AS database_name,
            current_user AS database_role, current_setting('server_version') AS server_version""").fetchone()


@logged_operation
def create_patient(first_name, last_name, date_of_birth, phone=None, email=None, address=None):
    db.require_role({"receptionist", "doctor", "nurse", "admin"})
    response = _client().table("patient").insert({
        "first_name": first_name,
        "last_name": last_name,
        "date_of_birth": date_of_birth,
        "phone": phone,
        "email": email,
        "address": address,
    }).select("patient_id").execute()
    return response.data[0]["patient_id"]


@logged_operation
def search_patients(term):
    db.require_role({"patient", "receptionist", "doctor", "nurse", "admin"})
    client = _client()
    fields = "patient_id,first_name,last_name,phone,email"
    # Separate filters keep the search text as an encoded value, not PostgREST syntax.
    found = {}
    for column in ("first_name", "last_name", "email"):
        response = client.table("patient").select(fields).ilike(column, f"%{term}%").limit(50).execute()
        for row in response.data:
            found[row["patient_id"]] = row
    return sorted(found.values(), key=lambda row: ((row["last_name"] or "").lower(),
                                                     (row["first_name"] or "").lower()))


@logged_operation
def update_patient_contact(patient_id, phone, email, address):
    db.require_role({"receptionist", "doctor", "nurse", "admin"})
    response = (_client().table("patient")
                .update({"phone": phone, "email": email, "address": address})
                .eq("patient_id", patient_id).select("patient_id").execute())
    return len(response.data)


@logged_operation
def schedule_appointment(patient_id, staff_id, appointment_date, appointment_time, reason):
    db.require_role({"receptionist", "doctor", "nurse", "admin"})
    response = _client().table("appointment").insert({
        "patient_id": patient_id,
        "staff_id": staff_id,
        "appointment_date": appointment_date,
        "appointment_time": appointment_time,
        "reason": reason,
        "status": "Scheduled",
    }).select("appointment_id").execute()
    return response.data[0]["appointment_id"]


@logged_operation
def record_payment(visit_id, amount, method, status="Paid"):
    db.require_role({"receptionist", "admin"})
    return _client().rpc("record_payment", {
        "p_visit_id": visit_id,
        "p_date": date.today().isoformat(),
        "p_amount": amount,
        "p_method": method,
        "p_status": status,
    }).execute().data


@logged_operation
def appointment_report(start_date, end_date):
    db.require_role({"receptionist", "doctor", "nurse", "admin"})
    response = (_client().table("vw_appointment_details")
                .select("appointment_id,appointment_date,appointment_time,patient_name,staff_name,reason,status")
                .gte("appointment_date", start_date)
                .lte("appointment_date", end_date)
                .order("appointment_date").order("appointment_time").execute())
    return response.data


@logged_operation
def list_medicines():
    db.require_role({"doctor", "pharmacist", "admin"})
    response = (_client().table("medicine")
                .select("medicine_id,medicine_name,category,stock_quantity")
                .order("medicine_name").execute())
    return response.data


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Community Health Clinic Supabase app")
    parser.add_argument("--check-connection", action="store_true",
                        help="check the private DATABASE_URL without changing data")
    args = parser.parse_args()
    if not args.check_connection:
        parser.error("use --check-connection to verify the configured database connection")
    try:
        details = check_connection()
    except Exception as error:
        print(f"PostgreSQL connection failed ({type(error).__name__}). Check docs/application.log.")
        raise SystemExit(1)
    print("PostgreSQL connection successful.")
    print("Database: {database_name}; role: {database_role}; server: {server_version}".format(**details))
