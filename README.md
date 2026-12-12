# Mavrista SQL Internship

SQL tasks completed as part of the SQL internship at Mavrista Technologies.

**Tools:** Microsoft SQL Server 2014, SQL Server Management Studio (SSMS)

| Task | Project | File |
|---|---|---|
| 1 | Bookstore Catalog Database | `task1_bookstore.sql` |
| 2 | E-Commerce Order Management Database | `task2_ecommerce.sql` |
| 4 | Hospital Appointment & Billing System | `task4_hospital.sql` |

## Task 1: Bookstore Catalog Database
**Problem:** spreadsheet tracking led to duplicate entries and pricing errors.

- Tables: authors, categories, books
- Primary keys, foreign keys, UNIQUE, CHECK and DEFAULT constraints
- 52 sample books
- CREATE, ALTER, DROP, INSERT, UPDATE and DELETE
- SELECT queries with filtering, sorting and LIKE search

**Output:** 51 books remain after one delete.

## Task 2: E-Commerce Order Management Database
**Problem:** customers, products and orders were not linked.

- Tables: customers, products, orders, order_items
- Many-to-many relationship between orders and products through order_items
- Foreign keys, NOT NULL, CHECK and UNIQUE email
- INNER JOIN and LEFT JOIN for order history and product sales
- GROUP BY, HAVING, SUM, COUNT and AVG

**Output:**

| Measure | Result |
|---|---|
| Total revenue | 13623.00 |
| Top customer | Arun Kumar (4591.00) |
| Best-selling product | USB Cable (11 units) |
| Average order value | 1702.88 |

## Task 4: Hospital Appointment & Billing System
**Problem:** a doctor must not be double-booked, and bills must not go missing.

- Tables: patients, doctors, appointments, treatments, bills
- Trigger to block overlapping appointments
- Views: doctor_schedule_view, patient_billing_summary
- Procedures: book_appointment, generate_bill
- Constraints and transactions (COMMIT / ROLLBACK)

**Output:** the `expected_error` message is intentional. It shows that double booking is blocked.

## How to Run
Open a task file in SSMS and press **F5**. Each script creates its own database and sample data.
