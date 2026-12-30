# Community Health Clinic data dictionary

PostgreSQL types are shown below. `PK` is a primary key, `FK` is a foreign key, `UK` is unique, and `NN` is not null. `IDENTITY` means PostgreSQL generates the identifier by default. Optional columns may be null unless a constraint says otherwise.

## PATIENT
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| patient_id | INTEGER | PK, IDENTITY | Unique patient identifier. |
| first_name | VARCHAR(60) | NN | Patient first name. |
| last_name | VARCHAR(60) | NN | Patient last name. |
| date_of_birth | DATE | NN | Patient birth date. |
| phone | VARCHAR(25) | Optional | Contact phone number. |
| email | VARCHAR(254) | UK, Optional | Unique email address when supplied. |
| address | VARCHAR(250) | Optional | Patient address. |

## STAFF
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| staff_id | INTEGER | PK, IDENTITY | Unique staff identifier. |
| first_name | VARCHAR(60) | NN | Staff first name. |
| last_name | VARCHAR(60) | NN | Staff last name. |
| role | VARCHAR(20) | NN, CHECK | Doctor, Nurse, Receptionist, or Pharmacist. |
| phone | VARCHAR(25) | Optional | Contact phone number. |
| email | VARCHAR(254) | NN, UK | Unique staff email address. |

## MEDICINE
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| medicine_id | INTEGER | PK, IDENTITY | Unique medicine identifier. |
| medicine_name | VARCHAR(120) | NN, UK | Unique medicine name. |
| category | VARCHAR(80) | NN | Medicine category. |
| unit_price | NUMERIC(10,2) | NN, CHECK >= 0 | Price per unit. |
| stock_quantity | INTEGER | NN, DEFAULT 0, CHECK >= 0 | Available stock count. |

## DIAGNOSIS
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| diagnosis_id | INTEGER | PK, IDENTITY | Unique diagnosis identifier. |
| diagnosis_name | VARCHAR(120) | NN, UK | Unique diagnosis name. |
| diagnosis_code | VARCHAR(30) | NN, UK | Unique diagnosis code. |
| description | TEXT | Optional | Diagnosis description. |

## APPOINTMENT
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| appointment_id | INTEGER | PK, IDENTITY | Unique appointment identifier. |
| patient_id | INTEGER | NN, FK to PATIENT | Patient booked for the appointment. |
| staff_id | INTEGER | NN, FK to STAFF | Assigned staff member. |
| appointment_date | DATE | NN | Appointment date. |
| appointment_time | TIME | NN | Appointment time. |
| reason | VARCHAR(300) | NN | Reason for the appointment. |
| status | VARCHAR(20) | NN, DEFAULT Scheduled, CHECK | Scheduled, Completed, Cancelled, or No-show. |
| staff/date/time | — | UK | Prevents a staff member from being double-booked. |

## VISIT
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| visit_id | INTEGER | PK, IDENTITY | Unique visit identifier. |
| appointment_id | INTEGER | NN, FK to APPOINTMENT, UK | Appointment for this visit; at most one visit per appointment. |
| patient_id | INTEGER | NN, FK to PATIENT | Patient seen. |
| staff_id | INTEGER | NN, FK to STAFF | Staff member conducting the visit. |
| visit_date | DATE | NN | Date of the visit. |
| notes | TEXT | Optional | Visit notes. |

## VISIT_DIAGNOSIS
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| visit_diagnosis_id | INTEGER | PK, IDENTITY | Unique link identifier. |
| visit_id | INTEGER | NN, FK to VISIT | Visit being classified. |
| diagnosis_id | INTEGER | NN, FK to DIAGNOSIS | Diagnosis linked to the visit. |
| visit_id/diagnosis_id | — | UK | A diagnosis can be linked only once to the same visit. |

## PRESCRIPTION
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| prescription_id | INTEGER | PK, IDENTITY | Unique prescription identifier. |
| visit_id | INTEGER | NN, FK to VISIT | Visit receiving the prescription. |
| staff_id | INTEGER | NN, FK to STAFF | Prescribing staff member. |
| prescription_date | DATE | NN | Date the prescription was written. |
| instructions | TEXT | Optional | General prescription instructions. |

## PRESCRIPTION_ITEM
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| prescription_item_id | INTEGER | PK, IDENTITY | Unique prescription item identifier. |
| prescription_id | INTEGER | NN, FK to PRESCRIPTION | Parent prescription. |
| medicine_id | INTEGER | NN, FK to MEDICINE | Medicine prescribed. |
| dosage | VARCHAR(200) | NN | Dosage instructions. |
| duration_days | INTEGER | NN, CHECK > 0 | Positive treatment duration. |
| quantity | INTEGER | NN, CHECK > 0 | Positive number of units prescribed. |
| prescription_id/medicine_id | — | UK | A medicine can occur once per prescription. |

## PAYMENT
| Attribute | Type | Key / constraint | Description |
|---|---|---|---|
| payment_id | INTEGER | PK, IDENTITY | Unique payment identifier. |
| visit_id | INTEGER | NN, FK to VISIT | Visit being paid for. |
| payment_date | DATE | NN | Date payment was recorded. |
| amount | NUMERIC(10,2) | NN, CHECK >= 0 | Payment amount. |
| payment_method | VARCHAR(20) | NN, CHECK | Cash, Card, or Insurance. |
| payment_status | VARCHAR(20) | NN, CHECK | Paid, Pending, or Waived. |

## Design note
VISIT retains `patient_id` and `staff_id` as well as its appointment foreign key, matching the supplied SQLite schema. The current database does not have a constraint that forces those two IDs to match the linked appointment. The team should state whether this is an accepted project rule or a future integrity improvement.
