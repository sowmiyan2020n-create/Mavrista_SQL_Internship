# Mavrista SQL Internship

SQL tasks completed as part of the SQL internship at Mavrista Technologies.

## Task 4: Hospital Appointment & Billing System

### Problem
A hospital needs to manage appointments, treatments and billing with strict data integrity. A doctor must not be double-booked, and bills must not go missing.

### Tools Used
- Microsoft SQL Server 2014
- SQL Server Management Studio (SSMS)

### Database Tables
| Table | Purpose |
|---|---|
| patients | Patient name, phone and date of birth |
| doctors | Doctor name and specialization |
| appointments | Patient, doctor, time slot and status |
| treatments | Treatment details and cost for each appointment |
| bills | Total amount and paid amount for each patient |

### Features
- **Constraints:** primary keys, foreign keys, NOT NULL, UNIQUE, CHECK and DEFAULT
- **Trigger** `trg_no_overlap`: blocks overlapping appointments for the same doctor
- **View** `doctor_schedule_view`: daily appointments per doctor
- **View** `patient_billing_summary`: billed, paid and outstanding amounts
- **Procedure** `book_appointment`: validates the details and books a slot
- **Procedure** `generate_bill`: creates a bill from completed, unbilled treatments
- **Transactions:** COMMIT and ROLLBACK with TRY...CATCH

### How to Run
1. Open `task4_hospital.sql` in SSMS.
2. Connect to your SQL Server.
3. Press **F5**. The script creates `HospitalDB`, its objects and sample data.

Note: running the script again drops and recreates these tables.

### Sample Output
**Overlap test**

`Doctor already has an appointment in this time slot.`

This error is intentional. It shows that double booking is blocked.

**Billing summary**

| Patient | Billed | Paid | Outstanding |
|---|---|---|---|
| Arun Kumar | 750.00 | 500.00 | 250.00 |
| Priya Devi | 0.00 | 0.00 | 0.00 |
| Karthik Raja | 600.00 | 0.00 | 600.00 |

### What I Learned
Views, stored procedures, triggers, transactions and data integrity constraints.
