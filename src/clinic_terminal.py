#Interactive command-line interface for the  clinic 
from getpass import getpass

from . import clinic_app


def _show_patients():
    term = input("Search name or email: ").strip()
    rows = clinic_app.search_patients(term)
    if not rows:
        print("No matching patients found.")
        return
    for row in rows:
        print("{patient_id}: {first_name} {last_name} | {phone} | {email}".format(
            patient_id=row["patient_id"], first_name=row["first_name"],
            last_name=row["last_name"], phone=row["phone"] or "no phone",
            email=row["email"] or "no email"))


def _create_patient():
    patient_id = clinic_app.create_patient(
        input("First name: ").strip(),
        input("Last name: ").strip(),
        input("Date of birth (YYYY-MM-DD): ").strip(),
        input("Phone (optional): ").strip() or None,
        input("Email (optional): ").strip() or None,
        input("Address (optional): ").strip() or None,
    )
    print(f"Patient created with ID {patient_id}.")


def _update_patient():
    patient_id = int(input("Patient ID: ").strip())
    phone = input("New phone (blank to clear): ").strip() or None
    email = input("New email (blank to clear): ").strip() or None
    address = input("New address (blank to clear): ").strip() or None
    changed = clinic_app.update_patient_contact(patient_id, phone, email, address)
    print("Patient contact updated." if changed else "Patient ID not found.")


def _schedule_appointment():
    appointment_id = clinic_app.schedule_appointment(
        int(input("Patient ID: ").strip()),
        int(input("Staff ID: ").strip()),
        input("Date (YYYY-MM-DD): ").strip(),
        input("Time (HH:MM): ").strip(),
        input("Reason: ").strip(),
    )
    print(f"Appointment scheduled with ID {appointment_id}.")


def _record_payment():
    payment_id = clinic_app.record_payment(
        int(input("Visit ID: ").strip()),
        float(input("Amount: ").strip()),
        input("Method (Cash, Card, Insurance): ").strip(),
        input("Status (Paid, Pending, Waived) [Paid]: ").strip() or "Paid",
    )
    print(f"Payment recorded with ID {payment_id}.")


def _show_medicines():
    rows = clinic_app.list_medicines()
    if not rows:
        print("No medicine records found.")
        return
    for row in rows:
        print("{medicine_id}: {medicine_name} | {category} | stock {stock_quantity}".format(**row))


def _appointment_report():
    rows = clinic_app.appointment_report(
        input("Start date (YYYY-MM-DD): ").strip(),
        input("End date (YYYY-MM-DD): ").strip(),
    )
    if not rows:
        print("No appointments in that date range.")
        return
    for row in rows:
        print("{appointment_id} | {appointment_date} {appointment_time} | "
              "{patient_name} | {staff_name} | {status} | {reason}".format(**row))


MENU = {
    "1": ("Search patients", _show_patients),
    "2": ("Create patient", _create_patient),
    "3": ("Update patient contact", _update_patient),
    "4": ("Schedule appointment", _schedule_appointment),
    "5": ("Record payment for an existing visit", _record_payment),
    "6": ("Appointment report", _appointment_report),
    "7": ("View medicine inventory", _show_medicines),
}

ROLE_OPTIONS = {
    "patient": ("1",),
    "receptionist": ("1", "2", "3", "4", "5", "6"),
    "doctor": ("1", "2", "3", "4", "6", "7"),
    "nurse": ("1", "2", "3", "4", "6"),
    "pharmacist": ("7",),
    "admin": tuple(MENU),
}


def main():
    print("Community Health Clinic PostgreSQL terminal")
    print("Sign in with a Supabase Auth account. Password input is hidden.")
    try:
        session = clinic_app.login(input("Email: ").strip(), getpass("Password: "))
    except Exception as error:
        print(f"Login failed: {error}")
        print("Check Supabase Auth settings and docs/application.log.")
        return

    role = session
    print(f"Signed in as {role}.")
    print("Operations and errors are logged in docs/application.log.")
    try:
        while True:
            print("\nClinic menu")
            for option in ROLE_OPTIONS[role]:
                print(f"{option} {MENU[option][0]}")
            print("0 Exit")
            choice = input("Choose an option: ").strip()
            if choice == "0":
                print("Goodbye.")
                return
            if choice not in ROLE_OPTIONS[role]:
                print("Choose one of the listed options.")
                continue
            action = MENU[choice]
            try:
                action[1]()
            except (ValueError, TypeError) as error:
                print(f"Invalid input: {error}")
            except Exception as error:
                print(f"Operation failed ({type(error).__name__}). Check docs/application.log.")
    finally:
        clinic_app.logout()


if __name__ == "__main__":
    main()
