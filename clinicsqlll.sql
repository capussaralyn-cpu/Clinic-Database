
USE clinic;

CREATE TABLE Department (
    Department_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(30) NOT NULL UNIQUE,
    Department_Description VARCHAR(100),
    Location VARCHAR(50),
    Nurse_In_Charge VARCHAR(50),
    Department_Head VARCHAR(50)
);


CREATE TABLE Medicine (
    Medicine_ID INT AUTO_INCREMENT PRIMARY KEY,
    Medicine_Name VARCHAR(50) NOT NULL UNIQUE,
    Dosage_Form VARCHAR(20) NOT NULL,
    Unit_Price DECIMAL(8,2) NOT NULL,
    Stock_Qty INT NOT NULL DEFAULT 0
);


CREATE TABLE InsuranceProvider (
    Provider_ID INT AUTO_INCREMENT PRIMARY KEY,
    Provider_Name VARCHAR(50) NOT NULL UNIQUE,
    Contact_No VARCHAR(15),
    Coverage_Type VARCHAR(30)
);


CREATE TABLE ClinicStaff (
    Staff_ID INT AUTO_INCREMENT PRIMARY KEY,
    Staff_Name VARCHAR(50) NOT NULL,
    Position VARCHAR(30),
    Department_ID INT NULL,
    Supervisor_ID INT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID),
    FOREIGN KEY (Supervisor_ID) REFERENCES ClinicStaff(Staff_ID)
);

CREATE TABLE Patient (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(20) NOT NULL,
    Last_Name VARCHAR(20) NOT NULL,
    Birth_Date DATE NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Contact_No VARCHAR(15),
    Address VARCHAR(100)
);


CREATE TABLE Doctor (
    Doctor_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(20) NOT NULL,
    Last_Name VARCHAR(20) NOT NULL,
    Department_ID INT NOT NULL,
    Specialization VARCHAR(50),
    Contact_No VARCHAR(15),
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);


CREATE TABLE Room (
    Room_ID INT AUTO_INCREMENT PRIMARY KEY,
    Room_Name VARCHAR(20) NOT NULL UNIQUE,
    Room_Type VARCHAR(30) NOT NULL,
    Department_ID INT NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);


CREATE TABLE DoctorSchedule (
    Schedule_ID INT AUTO_INCREMENT PRIMARY KEY,
    Doctor_ID INT NOT NULL,
    Room_ID INT NOT NULL,
    Day_Of_Week ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday') NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    FOREIGN KEY (Room_ID) REFERENCES Room(Room_ID)
);


CREATE TABLE Appointment (
    Appointment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Reason VARCHAR(100),
    Status ENUM('Scheduled', 'Completed', 'Cancelled', 'No-Show')
        NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    /* A doctor cannot be booked twice at the same date and time. */
    UNIQUE (Doctor_ID, Appointment_Date, Appointment_Time)
);


CREATE TABLE PatientInsurance (
    PatientInsurance_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Provider_ID INT NOT NULL,
    Policy_No VARCHAR(20) NOT NULL,
    Expiry_Date DATE NOT NULL,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Provider_ID) REFERENCES InsuranceProvider(Provider_ID)
);


CREATE TABLE MedicalRecord (
    Record_ID INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Diagnosis VARCHAR(100) NOT NULL,
    Treatment_Notes VARCHAR(200),
    Record_Date DATE NOT NULL,
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);


CREATE TABLE PatientBilling (
    Bill_ID INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_ID INT NOT NULL,
    Service VARCHAR(50) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);


CREATE TABLE BillingAudit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Bill_ID INT NOT NULL,
    Old_Amount DECIMAL(10,2),
    New_Amount DECIMAL(10,2),
    Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Bill_ID INT NOT NULL,
    Payment_Date DATE NOT NULL,
    Payment_Method ENUM('Cash', 'Credit Card', 'GCash', 'Insurance') NOT NULL,
    Amount_Paid DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (Bill_ID) REFERENCES PatientBilling(Bill_ID)
);


CREATE TABLE Prescription (
    Prescription_ID INT AUTO_INCREMENT PRIMARY KEY,
    Record_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Dosage_Instruction VARCHAR(100) NOT NULL,
    Quantity INT NOT NULL,
    FOREIGN KEY (Record_ID) REFERENCES MedicalRecord(Record_ID),
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);


DROP TRIGGER IF EXISTS trg_billing_after_update;

DELIMITER //
CREATE TRIGGER trg_billing_after_update
AFTER UPDATE ON PatientBilling
FOR EACH ROW
BEGIN
    IF OLD.Amount <> NEW.Amount THEN
        INSERT INTO BillingAudit (Bill_ID, Old_Amount, New_Amount)
        VALUES (OLD.Bill_ID, OLD.Amount, NEW.Amount);
    END IF;
END//
DELIMITER ;



USE clinic;

INSERT INTO Department -- 1
    (Department_Name, Department_Description, Location, Nurse_In_Charge, Department_Head)
VALUES
    ('General Medicine', 'Primary care and general consultations', 'Ground Floor, Room 101', 'Nurse Maria Santos', 'Dr. Elena Cruz'),
    ('Pediatrics', 'Medical care for infants and children', 'Ground Floor, Room 105', 'Nurse Liza Ramos', 'Dr. Paolo Reyes'),
    ('Dermatology', 'Skin, hair, and nail conditions', 'Second Floor, Room 201', NULL, 'Dr. Andrea Lim'),
    ('Dental', 'Oral health and dental procedures', 'Second Floor, Room 205', 'Nurse Joy Mendoza', 'Dr. Carlo Tan'),
    ('Cardiology', 'Heart and blood pressure care', 'Third Floor, Room 301', 'Nurse Ben Aquino', 'Dr. Ramon Bautista');

INSERT INTO Medicine -- 2
    (Medicine_Name, Dosage_Form, Unit_Price, Stock_Qty)
VALUES
    ('Paracetamol 500mg', 'Tablet', 3.50, 500),
    ('Amoxicillin 500mg', 'Capsule', 12.00, 300),
    ('Cetirizine 10mg', 'Tablet', 8.00, 250),
    ('Amlodipine 5mg', 'Tablet', 15.00, 200),
    ('Ibuprofen 200mg', 'Tablet', 5.00, 400);

INSERT INTO InsuranceProvider -- 3
    (Provider_Name, Contact_No, Coverage_Type)
VALUES
    ('PhilHealth', '028441-7442', 'National Health Insurance'),
    ('Maxicare', '028582-1900', 'HMO'),
    ('Intellicare', '028462-3000', 'HMO'),
    ('Medicard', '028841-0800', 'HMO'),
    ('Pacific Cross', '028688-1111', 'Private Insurance');

INSERT INTO ClinicStaff
    (Staff_Name, Position, Department_ID, Supervisor_ID)
VALUES
    ('Dr. Elena Cruz', 'Medical Director', 1, NULL),
    ('Nurse Maria Santos', 'Head Nurse', 1, 1),
    ('Nurse Liza Ramos', 'Nurse', 2, 2),
    ('Joy Mendoza', 'Receptionist', 4, 2),
    ('Ben Aquino', 'Billing Clerk', 5, 1);


INSERT INTO Patient -- 5
    (First_Name, Last_Name, Birth_Date, Gender, Contact_No, Address)
VALUES
    ('Juan', 'Dela Cruz', '1990-03-15', 'Male', '09181112201', 'Quezon City'),
    ('Maria', 'Santos', '1985-07-22', 'Female', '09181112202', 'Makati City'),
    ('Ana', 'Reyes', '2018-11-05', 'Female', '09181112203', 'Pasig City'),
    ('Pedro', 'Garcia', '1975-01-30', 'Male', '09181112204', 'Manila'),
    ('Liza', 'Mendoza', '1998-09-12', 'Female', '09181112205', 'Taguig City');

INSERT INTO Doctor -- 6
    (First_Name, Last_Name, Department_ID, Specialization, Contact_No)
VALUES
    ('Elena', 'Cruz', 1, 'Family Medicine', '09171234501'),
    ('Marco', 'Villanueva', 1, 'Internal Medicine', '09171234502'),
    ('Paolo', 'Reyes', 2, 'Pediatrics', '09171234503'),
    ('Andrea', 'Lim', 3, 'Dermatology', '09171234504'),
    ('Carlo', 'Tan', 4, 'General Dentistry', '09171234505');

INSERT INTO Room -- 7
    (Room_Name, Room_Type, Department_ID)
VALUES
    ('Room 101', 'Consultation Room', 1),
    ('Room 105', 'Pediatric Room', 2),
    ('Room 201', 'Examination Room', 3),
    ('Room 205', 'Dental Chair Room', 4),
    ('Room 301', 'ECG Room', 5);

INSERT INTO DoctorSchedule -- 8
    (Doctor_ID, Room_ID, Day_Of_Week, Start_Time, End_Time)
VALUES
    (1, 1, 'Monday', '08:00:00', '12:00:00'),
    (2, 1, 'Tuesday', '13:00:00', '17:00:00'),
    (3, 2, 'Wednesday', '09:00:00', '15:00:00'),
    (4, 3, 'Thursday', '10:00:00', '16:00:00'),
    (5, 4, 'Friday', '09:00:00', '17:00:00');

INSERT INTO Appointment -- 9
    (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Reason, Status)
VALUES
    (1, 1, '2026-09-01', '09:00:00', 'Annual check-up', 'Completed'),
    (2, 1, '2026-09-01', '10:00:00', 'Persistent cough', 'Completed'),
    (3, 3, '2026-09-02', '09:30:00', 'Child vaccination', 'Completed'),
    (4, 2, '2026-09-02', '11:00:00', 'High blood pressure follow-up', 'Completed'),
    (1, 5, '2026-09-03', '10:30:00', 'Dental cleaning', 'Scheduled');

INSERT INTO PatientInsurance -- 10
    (Patient_ID, Provider_ID, Policy_No, Expiry_Date)
VALUES
    (1, 1, 'PH-2026-0001', '2027-03-31'),
    (2, 2, 'MX-2026-0002', '2027-06-30'),
    (3, 3, 'IC-2026-0003', '2027-01-31'),
    (4, 4, 'MC-2026-0004', '2027-09-30'),
    (5, 5, 'PC-2026-0005', '2027-12-31');

INSERT INTO MedicalRecord -- 11
    (Appointment_ID, Diagnosis, Treatment_Notes, Record_Date)
VALUES
    (1, 'Healthy - no findings', 'Routine check-up. Advised yearly follow-up.', '2026-09-01'),
    (2, 'Acute bronchitis', 'Prescribed antibiotics and rest for one week.', '2026-09-01'),
    (3, 'Routine immunization', 'Vaccine administered without complications.', '2026-09-02'),
    (4, 'Hypertension', 'Continue maintenance medication. Monitor BP daily.', '2026-09-02'),
    (5, 'Dental plaque buildup', 'Cleaning scheduled. Advised regular brushing.', '2026-09-03');

INSERT INTO PatientBilling -- 12
    (Appointment_ID, Service, Amount)
VALUES
    (1, 'Consultation', 500.00),
    (2, 'Consultation', 600.00),
    (3, 'Vaccination', 1200.00),
    (4, 'Laboratory Test', 1500.00),
    (5, 'Dental Procedure', 2500.00);

INSERT INTO BillingAudit -- 13 (earlier price adjustments, before this lesson's trigger activity)
    (Bill_ID, Old_Amount, New_Amount, Changed_At)
VALUES
    (1, 450.00, 500.00, '2026-08-15 09:00:00'),
    (2, 550.00, 600.00, '2026-08-15 09:05:00'),
    (3, 1000.00, 1200.00, '2026-08-15 09:10:00'),
    (4, 1300.00, 1500.00, '2026-08-15 09:15:00'),
    (5, 2200.00, 2500.00, '2026-08-15 09:20:00');

INSERT INTO Payment -- 14
    (Bill_ID, Payment_Date, Payment_Method, Amount_Paid)
VALUES
    (1, '2026-09-01', 'Cash', 500.00),
    (2, '2026-09-01', 'GCash', 600.00),
    (3, '2026-09-02', 'Insurance', 1200.00),
    (4, '2026-09-02', 'Credit Card', 1500.00),
    (5, '2026-09-03', 'Cash', 2500.00);

INSERT INTO Prescription -- 15
    (Record_ID, Medicine_ID, Dosage_Instruction, Quantity)
VALUES
    (1, 1, 'Take 1 tablet every 6 hours only if needed', 10),
    (2, 2, 'Take 1 capsule every 8 hours for 7 days', 21),
    (3, 1, 'Take 1 tablet if fever occurs after vaccination', 6),
    (4, 4, 'Take 1 tablet once daily in the morning', 30),
    (5, 5, 'Take 1 tablet every 8 hours if pain occurs', 9);



SELECT 'Department' AS Table_Name, COUNT(*) AS Total_Records FROM Department

UNION ALL SELECT 'Medicine', COUNT(*) FROM Medicine

UNION ALL SELECT 'InsuranceProvider', COUNT(*) FROM InsuranceProvider

UNION ALL SELECT 'ClinicStaff', COUNT(*) FROM ClinicStaff

UNION ALL SELECT 'Patient', COUNT(*) FROM Patient

UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor

UNION ALL SELECT 'Room', COUNT(*) FROM Room

UNION ALL SELECT 'DoctorSchedule', COUNT(*) FROM DoctorSchedule

UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment

UNION ALL SELECT 'PatientInsurance', COUNT(*) FROM PatientInsurance

UNION ALL SELECT 'MedicalRecord', COUNT(*) FROM MedicalRecord

UNION ALL SELECT 'PatientBilling', COUNT(*) FROM PatientBilling

UNION ALL SELECT 'BillingAudit', COUNT(*) FROM BillingAudit

UNION ALL SELECT 'Payment', COUNT(*) FROM Payment

UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription;




SELECT * FROM Department;

SELECT * FROM Doctor;

SELECT * FROM Patient;

SELECT * FROM Appointment;

SELECT * FROM PatientBilling;





UPDATE Patient -- 1
SET Contact_No = '09999990003'
WHERE Patient_ID = 3;

UPDATE Department -- 2
SET Department_Head = 'Dr. Marco Villanueva'
WHERE Department_ID = 1;

SELECT * FROM Patient; -- 3

SELECT * FROM Department; -- 3



SELECT *
FROM Patient
WHERE Patient_ID = 1;




INSERT INTO Appointment -- 1
    (Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Reason, Status)
VALUES
    (5, 2, '2026-09-06', '14:00:00', 'Temporary booking', 'Scheduled');

DELETE FROM Appointment
WHERE Appointment_ID = 6;

SELECT * FROM Appointment; -- 3


 
SELECT * -- 1
FROM Patient
WHERE First_Name = 'Juan';

SELECT * -- 2
FROM Doctor
WHERE Department_ID = 1;

SELECT First_Name, Last_Name -- 3
FROM Patient
WHERE Last_Name = 'Santos';




SELECT * -- 1
FROM Patient
ORDER BY Last_Name ASC;

SELECT * -- 2
FROM Patient
ORDER BY Patient_ID DESC;

SELECT Department_Name, Department_Head -- 3
FROM Department
ORDER BY Department_Name ASC;



SELECT * -- 1
FROM Patient
WHERE First_Name LIKE 'M%';

SELECT * -- 2
FROM Patient
WHERE Last_Name LIKE '%s';

SELECT * -- 3
FROM Patient
WHERE First_Name LIKE '%ar%';



SELECT * -- 1
FROM Appointment
WHERE Doctor_ID = 1
AND Status = 'Completed';

SELECT * -- 2
FROM Doctor
WHERE Department_ID = 1
OR Department_ID = 2;

SELECT * -- 3
FROM Doctor
WHERE Department_ID IN (1, 3);

SELECT * -- 4
FROM Patient
WHERE Patient_ID BETWEEN 1 AND 3;




SELECT * -- 1
FROM Patient
LIMIT 2;

SELECT * -- 2
FROM Patient
ORDER BY Patient_ID DESC
LIMIT 2;



SELECT *
FROM Doctor
WHERE Department_ID IN (1, 3);



SELECT *
FROM Doctor
WHERE Department_ID NOT IN (1, 3);




SELECT *
FROM Patient
WHERE First_Name LIKE 'L%';



SELECT *
FROM Patient
WHERE First_Name LIKE '____';




SELECT *
FROM Department
WHERE Nurse_In_Charge IS NULL;




SELECT *
FROM Department
WHERE Nurse_In_Charge IS NOT NULL;



SELECT DISTINCT Department_ID
FROM Doctor;



SELECT *
FROM Doctor
LIMIT 2;


SELECT
    First_Name AS Patient_First_Name,
    Last_Name AS Patient_Last_Name
FROM Patient;



SELECT *
FROM Patient
ORDER BY Patient_ID ASC
LIMIT 2;



SELECT COUNT(*) AS Total_Patients
FROM Patient;




SELECT
    MIN(Patient_ID) AS Lowest_Patient_ID,
    MAX(Patient_ID) AS Highest_Patient_ID
FROM Patient;

SELECT
    MIN(Amount) AS Lowest_Bill,
    MAX(Amount) AS Highest_Bill
FROM PatientBilling;



SELECT AVG(Amount) AS Average_Bill
FROM PatientBilling;

SELECT SUM(Amount) AS Total_Billed
FROM PatientBilling;




SELECT Department_ID, COUNT(*) AS Total_Doctors
FROM Doctor
GROUP BY Department_ID;




SELECT Department_ID, COUNT(*) AS Total_Doctors
FROM Doctor
GROUP BY Department_ID
HAVING COUNT(*) > 1;



SELECT
    Doctor.First_Name, Doctor.Last_Name, Department.Department_Name
FROM Doctor
INNER JOIN Department ON Doctor.Department_ID = Department.Department_ID;



SELECT
    d.First_Name,
    d.Last_Name,
    dep.Department_Name,
    dep.Department_Head
FROM Doctor AS d
INNER JOIN Department AS dep
ON d.Department_ID = dep.Department_ID;




SELECT
    p.First_Name,
    p.Last_Name,
    a.Appointment_Date
FROM Patient AS p
LEFT JOIN Appointment AS a
ON p.Patient_ID = a.Patient_ID;


SELECT
    p.First_Name AS Patient_First_Name,
    p.Last_Name AS Patient_Last_Name,
    d.Last_Name AS Doctor_Last_Name,
    a.Appointment_Date
FROM Appointment AS a
INNER JOIN Patient AS p
ON a.Patient_ID = p.Patient_ID
INNER JOIN Doctor AS d
ON a.Doctor_ID = d.Doctor_ID;



SELECT
    First_Name,
    Last_Name,
    Department_ID,
    CASE
        WHEN Department_ID = 1 THEN 'General Medicine'
        WHEN Department_ID = 2 THEN 'Pediatrics'
        WHEN Department_ID = 3 THEN 'Dermatology'
        WHEN Department_ID = 4 THEN 'Dental'
        WHEN Department_ID = 5 THEN 'Cardiology'
        ELSE 'Unassigned'
    END AS Assigned_Department
FROM Doctor;




SELECT
    d.Doctor_ID,
    d.First_Name,
    d.Last_Name,
    dep.Department_Name
FROM Doctor AS d
INNER JOIN Department AS dep
    ON d.Department_ID = dep.Department_ID;



SELECT
    p.First_Name,
    p.Last_Name,
    d.Last_Name AS Doctor,
    a.Appointment_Date
FROM Appointment AS a
INNER JOIN Patient AS p
    ON a.Patient_ID = p.Patient_ID
INNER JOIN Doctor AS d
    ON a.Doctor_ID = d.Doctor_ID;




SELECT
    p.Patient_ID,
    p.First_Name,
    p.Last_Name,
    a.Appointment_Date
FROM Patient AS p
LEFT JOIN Appointment AS a
    ON p.Patient_ID = a.Patient_ID;




SELECT
    dep.Department_Name,
    d.First_Name,
    d.Last_Name
FROM Doctor AS d
RIGHT JOIN Department AS dep
    ON d.Department_ID = dep.Department_ID;



SELECT
    d.First_Name,
    d.Last_Name,
    dep.Department_Name
FROM Doctor AS d
INNER JOIN Department AS dep
    ON d.Department_ID = dep.Department_ID
WHERE dep.Department_Name = 'General Medicine';



SELECT
    s.Staff_Name AS Staff_Member,
    s.Position,
    sup.Staff_Name AS Supervisor
FROM ClinicStaff AS s
LEFT JOIN ClinicStaff AS sup
    ON s.Supervisor_ID = sup.Staff_ID;



SELECT *
FROM Doctor
WHERE Department_ID = 1;



SELECT First_Name, Last_Name
FROM Patient;



SELECT First_Name AS Doctor_Name
FROM Doctor
WHERE Department_ID = 1

UNION

SELECT First_Name AS Doctor_Name
FROM Doctor
WHERE Department_ID = 2;


SELECT
    d.First_Name,
    dep.Department_Name
FROM Doctor AS d
CROSS JOIN Department AS dep;



SELECT
    Bill_ID,
    Service,
    Amount
FROM PatientBilling
WHERE Amount > (
    SELECT AVG(Amount)
    FROM PatientBilling
);



SELECT
    Department_Name
FROM Department
WHERE Department_ID IN (
    SELECT Department_ID
    FROM Doctor
);



SELECT
    First_Name,
    Last_Name
FROM Patient
WHERE Patient_ID NOT IN (
    SELECT Patient_ID
    FROM Appointment
    WHERE Patient_ID IS NOT NULL
);

SELECT
    Department_Name
FROM Department
WHERE Department_ID NOT IN (
    SELECT Department_ID
    FROM Doctor
    WHERE Department_ID IS NOT NULL
);




SELECT
    Bill_ID,
    Service,
    Amount
FROM PatientBilling
WHERE Appointment_ID IN (
    SELECT Appointment_ID
    FROM Appointment
    WHERE Doctor_ID IN (
        SELECT Doctor_ID
        FROM Doctor
        WHERE Department_ID = (
            SELECT Department_ID
            FROM Department
            WHERE Department_Name = 'General Medicine'
        )
    )
);




SELECT
    pb.Bill_ID,
    pb.Service,
    pb.Amount
FROM PatientBilling AS pb
WHERE pb.Amount > (
    SELECT AVG(pb2.Amount)
    FROM PatientBilling AS pb2
    WHERE pb2.Service = pb.Service
);



SELECT
    dep.Department_Name,
    AVG(pb.Amount) AS Average_Bill,
    COUNT(pb.Bill_ID) AS Total_Bills
FROM Department AS dep
INNER JOIN Doctor AS d
    ON dep.Department_ID = d.Department_ID
INNER JOIN Appointment AS a
    ON d.Doctor_ID = a.Doctor_ID
INNER JOIN PatientBilling AS pb
    ON a.Appointment_ID = pb.Appointment_ID
WHERE pb.Amount >= 400
GROUP BY dep.Department_ID, dep.Department_Name
HAVING AVG(pb.Amount) >= 500
ORDER BY Average_Bill DESC
LIMIT 5;



EXPLAIN
SELECT
    d.First_Name,
    d.Last_Name,
    dep.Department_Name
FROM Doctor AS d
INNER JOIN Department AS dep
    ON d.Department_ID = dep.Department_ID
WHERE dep.Department_Name = 'General Medicine';



USE clinicappointment;


ALTER TABLE PatientBilling ENGINE = InnoDB;
ALTER TABLE BillingAudit ENGINE = InnoDB;




SET @bill1 = NULL;
SET @bill2 = NULL;

SELECT Bill_ID
INTO @bill1
FROM PatientBilling
ORDER BY Bill_ID
LIMIT 1;

SELECT Bill_ID
INTO @bill2
FROM PatientBilling
WHERE Bill_ID > @bill1
ORDER BY Bill_ID
LIMIT 1;



SELECT
    @bill1 AS First_Bill_ID,
    @bill2 AS Second_Bill_ID;



START TRANSACTION;

UPDATE PatientBilling
SET Amount = 9999.00
WHERE Bill_ID = @bill1;



SELECT *
FROM PatientBilling
WHERE Bill_ID = @bill1;



ROLLBACK;


SELECT *
FROM PatientBilling
WHERE Bill_ID = @bill1;



START TRANSACTION;

UPDATE PatientBilling
SET Amount = Amount + 50
WHERE Bill_ID = @bill1;



SELECT *
FROM PatientBilling
WHERE Bill_ID = @bill1;


COMMIT;



SELECT *
FROM PatientBilling
WHERE Bill_ID = @bill1;



START TRANSACTION;


UPDATE PatientBilling
SET Amount = 650.00
WHERE Bill_ID = @bill1;


SAVEPOINT first_update;


UPDATE PatientBilling
SET Amount = 750.00
WHERE Bill_ID = @bill2;


ROLLBACK TO SAVEPOINT first_update;


SELECT *
FROM PatientBilling
WHERE Bill_ID IN (@bill1, @bill2)
ORDER BY Bill_ID;


COMMIT;


SELECT *
FROM PatientBilling
WHERE Bill_ID IN (@bill1, @bill2)
ORDER BY Bill_ID;


SELECT *
FROM BillingAudit
WHERE Bill_ID IN (@bill1, @bill2)
ORDER BY Audit_ID;


SELECT
    d.First_Name,
    d.Last_Name,
    ds.Day_Of_Week,
    ds.Start_Time,
    ds.End_Time,
    r.Room_Name
FROM DoctorSchedule AS ds
INNER JOIN Doctor AS d ON ds.Doctor_ID = d.Doctor_ID
INNER JOIN Room AS r ON ds.Room_ID = r.Room_ID;


SELECT
    p.First_Name,
    p.Last_Name,
    ip.Provider_Name,
    pi.Policy_No,
    pi.Expiry_Date
FROM Patient AS p
INNER JOIN PatientInsurance AS pi ON p.Patient_ID = pi.Patient_ID
INNER JOIN InsuranceProvider AS ip ON pi.Provider_ID = ip.Provider_ID;


SELECT
    p.First_Name,
    p.Last_Name,
    mr.Diagnosis,
    m.Medicine_Name,
    pr.Dosage_Instruction,
    pr.Quantity
FROM Patient AS p
INNER JOIN Appointment AS a ON p.Patient_ID = a.Patient_ID
INNER JOIN MedicalRecord AS mr ON a.Appointment_ID = mr.Appointment_ID
INNER JOIN Prescription AS pr ON mr.Record_ID = pr.Record_ID
INNER JOIN Medicine AS m ON pr.Medicine_ID = m.Medicine_ID;


SELECT
    pb.Bill_ID,
    pb.Service,
    pb.Amount AS Billed_Amount,
    pay.Amount_Paid,
    pay.Payment_Method
FROM PatientBilling AS pb
LEFT JOIN Payment AS pay ON pb.Bill_ID = pay.Bill_ID;
