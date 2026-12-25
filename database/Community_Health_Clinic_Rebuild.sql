
PRAGMA foreign_keys = ON;
DROP TABLE IF EXISTS PAYMENT;
DROP TABLE IF EXISTS PRESCRIPTION_ITEM;
DROP TABLE IF EXISTS PRESCRIPTION;
DROP TABLE IF EXISTS VISIT_DIAGNOSIS;
DROP TABLE IF EXISTS DIAGNOSIS;
DROP TABLE IF EXISTS VISIT;
DROP TABLE IF EXISTS APPOINTMENT;
DROP TABLE IF EXISTS MEDICINE;
DROP TABLE IF EXISTS STAFF;
DROP TABLE IF EXISTS PATIENT;
CREATE TABLE PATIENT (
 patient_id INTEGER PRIMARY KEY,
 first_name TEXT NOT NULL,
 last_name TEXT NOT NULL,
 date_of_birth TEXT NOT NULL,
 phone TEXT,
 email TEXT UNIQUE,
 address TEXT
);
CREATE TABLE STAFF (
 staff_id INTEGER PRIMARY KEY,
 first_name TEXT NOT NULL,
 last_name TEXT NOT NULL,
 role TEXT NOT NULL CHECK(role IN ('Doctor','Nurse','Receptionist','Pharmacist')),
 phone TEXT,
 email TEXT UNIQUE NOT NULL
);
CREATE TABLE MEDICINE (
 medicine_id INTEGER PRIMARY KEY,
 medicine_name TEXT UNIQUE NOT NULL,
 category TEXT NOT NULL,
 unit_price NUMERIC NOT NULL CHECK(unit_price >= 0),
 stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK(stock_quantity >= 0)
);
CREATE TABLE APPOINTMENT (
 appointment_id INTEGER PRIMARY KEY,
 patient_id INTEGER NOT NULL,
 staff_id INTEGER NOT NULL,
 appointment_date TEXT NOT NULL,
 appointment_time TEXT NOT NULL,
 reason TEXT NOT NULL,
 status TEXT NOT NULL CHECK(status IN ('Scheduled','Completed','Cancelled','No-show')),
 FOREIGN KEY(patient_id) REFERENCES PATIENT(patient_id),
 FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id),
 UNIQUE(staff_id, appointment_date, appointment_time)
);
CREATE TABLE VISIT (
 visit_id INTEGER PRIMARY KEY,
 appointment_id INTEGER UNIQUE NOT NULL,
 patient_id INTEGER NOT NULL,
 staff_id INTEGER NOT NULL,
 visit_date TEXT NOT NULL,
 notes TEXT,
 FOREIGN KEY(appointment_id) REFERENCES APPOINTMENT(appointment_id),
 FOREIGN KEY(patient_id) REFERENCES PATIENT(patient_id),
 FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id)
);
CREATE TABLE DIAGNOSIS (
 diagnosis_id INTEGER PRIMARY KEY,
 diagnosis_name TEXT UNIQUE NOT NULL,
 diagnosis_code TEXT UNIQUE NOT NULL,
 description TEXT
);
CREATE TABLE VISIT_DIAGNOSIS (
 visit_diagnosis_id INTEGER PRIMARY KEY,
 visit_id INTEGER NOT NULL,
 diagnosis_id INTEGER NOT NULL,
 FOREIGN KEY(visit_id) REFERENCES VISIT(visit_id),
 FOREIGN KEY(diagnosis_id) REFERENCES DIAGNOSIS(diagnosis_id),
 UNIQUE(visit_id, diagnosis_id)
);
CREATE TABLE PRESCRIPTION (
 prescription_id INTEGER PRIMARY KEY,
 visit_id INTEGER NOT NULL,
 staff_id INTEGER NOT NULL,
 prescription_date TEXT NOT NULL,
 instructions TEXT,
 FOREIGN KEY(visit_id) REFERENCES VISIT(visit_id),
 FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id)
);
CREATE TABLE PRESCRIPTION_ITEM (
 prescription_item_id INTEGER PRIMARY KEY,
 prescription_id INTEGER NOT NULL,
 medicine_id INTEGER NOT NULL,
 dosage TEXT NOT NULL,
 duration_days INTEGER NOT NULL CHECK(duration_days > 0),
 quantity INTEGER NOT NULL CHECK(quantity > 0),
 FOREIGN KEY(prescription_id) REFERENCES PRESCRIPTION(prescription_id),
 FOREIGN KEY(medicine_id) REFERENCES MEDICINE(medicine_id),
 UNIQUE(prescription_id, medicine_id)
);
CREATE TABLE PAYMENT (
 payment_id INTEGER PRIMARY KEY,
 visit_id INTEGER NOT NULL,
 payment_date TEXT NOT NULL,
 amount NUMERIC NOT NULL CHECK(amount >= 0),
 payment_method TEXT NOT NULL CHECK(payment_method IN ('Cash','Card','Insurance')),
 payment_status TEXT NOT NULL CHECK(payment_status IN ('Paid','Pending','Waived')),
 FOREIGN KEY(visit_id) REFERENCES VISIT(visit_id)
);
