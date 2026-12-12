/* Task 4: Hospital Appointment & Billing System (SQL Server 2014+) */

IF DB_ID('HospitalDB') IS NULL CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

IF OBJECT_ID('treatments', 'U') IS NOT NULL DROP TABLE treatments;
IF OBJECT_ID('bills', 'U') IS NOT NULL DROP TABLE bills;
IF OBJECT_ID('appointments', 'U') IS NOT NULL DROP TABLE appointments;
IF OBJECT_ID('doctors', 'U') IS NOT NULL DROP TABLE doctors;
IF OBJECT_ID('patients', 'U') IS NOT NULL DROP TABLE patients;
GO

/* ---------- Tables ---------- */
CREATE TABLE patients (
    patient_id   INT IDENTITY PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    phone        VARCHAR(15)  NOT NULL UNIQUE,
    dob          DATE         NOT NULL
);

CREATE TABLE doctors (
    doctor_id      INT IDENTITY PRIMARY KEY,
    doctor_name    VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL
);

CREATE TABLE appointments (
    appointment_id INT IDENTITY PRIMARY KEY,
    patient_id     INT NOT NULL REFERENCES patients(patient_id),
    doctor_id      INT NOT NULL REFERENCES doctors(doctor_id),
    start_time     DATETIME2(0) NOT NULL,
    end_time       DATETIME2(0) NOT NULL,
    status         VARCHAR(20)  NOT NULL DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled')),
    CHECK (end_time > start_time)
);

CREATE TABLE bills (
    bill_id      INT IDENTITY PRIMARY KEY,
    patient_id   INT NOT NULL REFERENCES patients(patient_id),
    bill_date    DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    paid_amount  DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (paid_amount >= 0),
    CHECK (paid_amount <= total_amount)
);

CREATE TABLE treatments (
    treatment_id   INT IDENTITY PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES appointments(appointment_id),
    description    VARCHAR(200)  NOT NULL,
    cost           DECIMAL(10,2) NOT NULL CHECK (cost >= 0),
    status         VARCHAR(20)   NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending', 'Completed')),
    bill_id        INT NULL REFERENCES bills(bill_id)
);
GO

/* ---------- Trigger: no overlapping appointments ---------- */
IF OBJECT_ID('trg_no_overlap', 'TR') IS NOT NULL DROP TRIGGER trg_no_overlap;
GO
CREATE TRIGGER trg_no_overlap
ON appointments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Lock the doctor rows so two sessions cannot book at the same moment
    DECLARE @locked INT;
    SELECT @locked = COUNT(*)
    FROM doctors WITH (UPDLOCK, HOLDLOCK)
    WHERE doctor_id IN (SELECT doctor_id FROM inserted);

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN appointments a
          ON a.doctor_id = i.doctor_id
         AND a.appointment_id <> i.appointment_id
         AND a.start_time < i.end_time
         AND a.end_time > i.start_time
        WHERE i.status <> 'Cancelled' AND a.status <> 'Cancelled'
    )
        THROW 50001, 'Doctor already has an appointment in this time slot.', 1;
END;
GO

/* ---------- Views ---------- */
IF OBJECT_ID('doctor_schedule_view', 'V') IS NOT NULL DROP VIEW doctor_schedule_view;
GO
CREATE VIEW doctor_schedule_view AS
SELECT d.doctor_id, d.doctor_name,
       CAST(a.start_time AS DATE) AS appointment_date,
       a.start_time, a.end_time, p.patient_name, a.status
FROM appointments a
JOIN doctors d  ON d.doctor_id = a.doctor_id
JOIN patients p ON p.patient_id = a.patient_id
WHERE a.status <> 'Cancelled';
GO

IF OBJECT_ID('patient_billing_summary', 'V') IS NOT NULL DROP VIEW patient_billing_summary;
GO
CREATE VIEW patient_billing_summary AS
SELECT p.patient_id, p.patient_name,
       COALESCE(SUM(b.total_amount), 0) AS total_billed,
       COALESCE(SUM(b.paid_amount), 0)  AS total_paid,
       COALESCE(SUM(b.total_amount - b.paid_amount), 0) AS outstanding_balance
FROM patients p
LEFT JOIN bills b ON b.patient_id = p.patient_id
GROUP BY p.patient_id, p.patient_name;
GO

/* ---------- Procedures ---------- */
IF OBJECT_ID('book_appointment', 'P') IS NOT NULL DROP PROCEDURE book_appointment;
GO
CREATE PROCEDURE book_appointment
    @patient_id INT,
    @doctor_id  INT,
    @start_time DATETIME2(0),
    @end_time   DATETIME2(0)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM patients WHERE patient_id = @patient_id)
            THROW 50002, 'Patient not found.', 1;
        IF NOT EXISTS (SELECT 1 FROM doctors WHERE doctor_id = @doctor_id)
            THROW 50003, 'Doctor not found.', 1;
        IF @end_time <= @start_time
            THROW 50004, 'End time must be after start time.', 1;

        BEGIN TRANSACTION;
            INSERT INTO appointments (patient_id, doctor_id, start_time, end_time)
            VALUES (@patient_id, @doctor_id, @start_time, @end_time);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

IF OBJECT_ID('generate_bill', 'P') IS NOT NULL DROP PROCEDURE generate_bill;
GO
CREATE PROCEDURE generate_bill
    @patient_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
            DECLARE @bill_id INT, @locked INT;

            -- One bill generation per patient at a time
            SELECT @locked = patient_id
            FROM patients WITH (UPDLOCK, HOLDLOCK)
            WHERE patient_id = @patient_id;

            IF NOT EXISTS (
                SELECT 1
                FROM treatments t
                JOIN appointments a ON a.appointment_id = t.appointment_id
                WHERE a.patient_id = @patient_id
                  AND t.status = 'Completed' AND t.bill_id IS NULL
            )
                THROW 50005, 'No unbilled completed treatments.', 1;

            INSERT INTO bills (patient_id, total_amount) VALUES (@patient_id, 0);
            SET @bill_id = SCOPE_IDENTITY();

            UPDATE t SET t.bill_id = @bill_id
            FROM treatments t
            JOIN appointments a ON a.appointment_id = t.appointment_id
            WHERE a.patient_id = @patient_id
              AND t.status = 'Completed' AND t.bill_id IS NULL;

            UPDATE bills
            SET total_amount = (SELECT SUM(cost) FROM treatments WHERE bill_id = @bill_id)
            WHERE bill_id = @bill_id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ---------- Sample data ---------- */
INSERT INTO patients (patient_name, phone, dob) VALUES
('Arun Kumar', '9000000001', '1998-04-12'),
('Priya Devi', '9000000002', '2001-09-30'),
('Karthik Raja', '9000000003', '1985-01-22');

INSERT INTO doctors (doctor_name, specialization) VALUES
('Dr. Meena', 'General Medicine'),
('Dr. Suresh', 'Cardiology');

EXEC book_appointment 1, 1, '2026-12-14T10:00:00', '2026-12-14T10:30:00';
EXEC book_appointment 2, 1, '2026-12-14T10:30:00', '2026-12-14T11:00:00';
EXEC book_appointment 3, 2, '2026-12-14T10:00:00', '2026-12-14T10:45:00';

INSERT INTO treatments (appointment_id, description, cost, status) VALUES
(1, 'Consultation', 300, 'Completed'),
(1, 'Blood test', 450, 'Completed'),
(3, 'ECG', 600, 'Completed'),
(2, 'Consultation', 300, 'Pending');

EXEC generate_bill 1;
EXEC generate_bill 3;
UPDATE bills SET paid_amount = 500 WHERE patient_id = 1;
GO

/* ---------- Tests ---------- */
-- Should fail: overlaps Dr. Meena's 10:00 slot
BEGIN TRY
    EXEC book_appointment 3, 1, '2026-12-14T10:15:00', '2026-12-14T10:45:00';
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS expected_error;
END CATCH;

SELECT * FROM doctor_schedule_view ORDER BY doctor_name, start_time;
SELECT * FROM patient_billing_summary;s


SELECT * FROM patients;
SELECT * FROM doctors;
SELECT * FROM appointments;
SELECT * FROM treatments;
SELECT * FROM Bills;