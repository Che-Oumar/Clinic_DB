# Community Health Clinic ERD

```mermaid
erDiagram
  PATIENT ||--o{ APPOINTMENT : books
  STAFF ||--o{ APPOINTMENT : assigned
  APPOINTMENT ||--o| VISIT : results_in
  PATIENT ||--o{ VISIT : attends
  STAFF ||--o{ VISIT : conducts
  VISIT ||--o{ VISIT_DIAGNOSIS : has
  DIAGNOSIS ||--o{ VISIT_DIAGNOSIS : classifies
  VISIT ||--o{ PRESCRIPTION : receives
  STAFF ||--o{ PRESCRIPTION : prescribes
  PRESCRIPTION ||--o{ PRESCRIPTION_ITEM : contains
  MEDICINE ||--o{ PRESCRIPTION_ITEM : item
  VISIT ||--o{ PAYMENT : billed_by

  PATIENT { int patient_id PK; string first_name; string last_name; date date_of_birth; string phone; string email UK; string address }
  STAFF { int staff_id PK; string first_name; string last_name; string role; string phone; string email UK }
  APPOINTMENT { int appointment_id PK; int patient_id FK; int staff_id FK; date appointment_date; string appointment_time; string reason; string status }
  VISIT { int visit_id PK; int appointment_id FK_UK; int patient_id FK; int staff_id FK; date visit_date; string notes }
  DIAGNOSIS { int diagnosis_id PK; string diagnosis_name UK; string diagnosis_code UK; string description }
  VISIT_DIAGNOSIS { int visit_diagnosis_id PK; int visit_id FK; int diagnosis_id FK }
  MEDICINE { int medicine_id PK; string medicine_name UK; string category; decimal unit_price; int stock_quantity }
  PRESCRIPTION { int prescription_id PK; int visit_id FK; int staff_id FK; date prescription_date; string instructions }
  PRESCRIPTION_ITEM { int prescription_item_id PK; int prescription_id FK; int medicine_id FK; string dosage; int duration_days; int quantity }
  PAYMENT { int payment_id PK; int visit_id FK; date payment_date; decimal amount; string payment_method; string payment_status }
```

The associative tables `VISIT_DIAGNOSIS` and `PRESCRIPTION_ITEM` implement the many-to-many relationships. A visit references one appointment, and `VISIT.appointment_id` is unique, so an appointment can have zero or one visit.
