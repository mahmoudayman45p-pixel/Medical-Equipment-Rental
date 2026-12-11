/* ============================================================================
   PHASE 2 - Modifying Data, Retrieving Data & Views
   Database: medical_rentalEQ (Continuing Phase 1 without recreating DB)
   ============================================================================ */

USE medical_rentalEQ;
GO

/* ============================================================================
   PART 1: Modifying Data (INSERT, UPDATE, DELETE, TRUNCATE)
   - Minimum 5 rows per table (Parent tables first, respecting all constraints)
   - At least one multi-row INSERT
   - At least 2 UPDATE statements with WHERE
   - At least 2 DELETE statements with WHERE
   - 1 TRUNCATE on a table not referenced by any Foreign Key
   ============================================================================ */

-- 1.1 INSERT into Parent Tables first (Customers & Equipment_categories)

-- Multi-row INSERT into Customers (6 rows)
INSERT INTO Customers (customername, phone, email, address)
VALUES 
    ('Al-Amal Hospital', '01011223344', 'procurement@alamal-hosp.eg', 'Nasr City, Cairo'),
    ('Dr. Tarek Mahmoud Clinic', '01122334455', 'dr.tarek@clinic.eg', 'Dokki, Giza'),
    ('Nile Care Medical Center', '01233445566', 'info@nilecare.eg', 'Maadi, Cairo'),
    ('Shifa Specialty Hospital', '01099887766', 'orders@shifahosp.eg', 'Smouha, Alexandria'),
    ('Dr. Sara Hassan', '01555667788', 'sara.hassan@med.eg', 'Heliopolis, Cairo'),
    ('Future Rehab Center', '01044556677', 'admin@futurerehab.eg', '6th of October, Giza');

-- Multi-row INSERT into Equipment_categories (5 rows)
INSERT INTO Equipment_categories (categoryname)
VALUES 
    ('Respiratory & ICU'),
    ('Diagnostic Imaging'),
    ('Patient Monitoring'),
    ('Mobility & Rehabilitation'),
    ('Surgical Equipment');

-- 1.2 INSERT into Child Table: medical_equipment (6 rows)
-- Note: condition constraint in Phase 1 allows ('GOOD', 'POOR"', 'FAIR')
INSERT INTO medical_equipment (categoryID, serialnumber, daily_rental, availabilitystatus, condition)
VALUES 
    (1, 'SN-VENT-1001', 1500.00, 'RENTED', 'GOOD'),
    (1, 'SN-OXY-1002', 450.00, 'AVAILABLE', 'GOOD'),
    (2, 'SN-ULTRA-2001', 2200.00, 'RENTED', 'GOOD'),
    (3, 'SN-ECG-3001', 600.00, 'AVAILABLE', 'FAIR'),
    (4, 'SN-WHEEL-4001', 150.00, 'UNDER MAINTENANCE', 'FAIR'),
    (5, 'SN-SUCT-5001', 500.00, 'AVAILABLE', 'GOOD');

-- 1.3 INSERT into Child Table: Rentals (6 rows)
INSERT INTO Rentals (customerID, rentalDate, startdate, enddate, rentalstatus)
VALUES 
    (1, '2026-10-01', '2026-10-02', '2026-10-12', 'COMPLETED'),
    (2, '2026-10-10', '2026-10-11', '2026-10-20', 'ACTIVE'),
    (3, '2026-10-15', '2026-10-16', '2026-10-25', 'ACTIVE'),
    (4, '2026-10-18', '2026-10-20', '2026-10-30', 'PENDING'),
    (5, '2026-10-20', '2026-10-21', '2026-10-24', 'CANCELED'),
    (1, '2026-10-22', '2026-10-23', '2026-11-05', 'PENDING');

-- 1.4 INSERT into Child Table: Rental_details (6 rows)
INSERT INTO Rental_details (rentalID, equipmentID, quantity)
VALUES 
    (1, 1, 2),
    (1, 4, 3),
    (2, 3, 1),
    (3, 1, 1),
    (4, 2, 4),
    (6, 6, 2);

-- 1.5 INSERT into Child Table: Payments (6 rows)
INSERT INTO Payments (rentalID, paymentdate, amount, paymentmethod, paymentstatus)
VALUES 
    (1, '2026-10-02', 48000.00, 'Bank Transfer', 'Paid'),
    (2, '2026-10-11', 19800.00, 'Card', 'Paid'),
    (3, '2026-10-16', 13500.00, 'Cash', 'Paid'),
    (4, '2026-10-18', 18000.00, 'Bank Transfer', 'Pending'),
    (5, '2026-10-20', 1800.00, 'Cash', 'Failed'),
    (6, '2026-10-22', 13000.00, 'Card', 'Pending');

-- 1.6 INSERT into Child Table: Maintenance (6 rows)
INSERT INTO Maintenance (equipmentID, maintenanceDate, Description, Cost, MaintenanceStatus)
VALUES 
    (5, '2026-10-05', 'Wheelchair brake and frame calibration', 350.00, 'In Progress'),
    (4, '2026-09-15', 'ECG lead sensor replacement', 800.00, 'Completed'),
    (1, '2026-08-20', 'Ventilator filter and valve servicing', 1200.00, 'Completed'),
    (3, '2026-09-01', 'Ultrasound probe testing', 950.00, 'Completed'),
    (2, '2026-10-25', 'Routine oxygen concentrator check', 250.00, 'Pending'),
    (6, '2026-10-26', 'Suction pump pressure check', 300.00, 'Pending');

-- 1.7 UPDATE Statements (At least 2 with WHERE)
-- Update 1: Mark pending rental #4 as ACTIVE
UPDATE Rentals
SET rentalstatus = 'ACTIVE'
WHERE rentalID = 4 AND rentalstatus = 'PENDING';

-- Update 2: Increase daily rental rate by 10% for Respiratory & ICU equipment (categoryID = 1)
UPDATE medical_equipment
SET daily_rental = daily_rental * 1.10
WHERE categoryID = 1;

-- 1.8 DELETE Statements (At least 2 with WHERE)
-- Delete 1: Remove failed payment records
DELETE FROM Payments
WHERE paymentstatus = 'Failed' AND rentalID = 5;

-- Delete 2: Remove canceled rental #5 (safe now that its child payment row was deleted)
DELETE FROM Rentals
WHERE rentalstatus = 'CANCELED' AND rentalID = 5;

-- 1.9 TRUNCATE Statement (1 TRUNCATE on a table not referenced by any Foreign Key)
-- Create a backup copy table of Equipment_categories (not referenced by any FK) and truncate it
SELECT * INTO Equipment_categories_Backup
FROM Equipment_categories;

TRUNCATE TABLE Equipment_categories_Backup;
GO


/* ============================================================================
   PART 2: SELECT & Sub-queries
   - At least 3 queries using column/table aliases, WHERE (AND/OR, LIKE, IN, BETWEEN),
     and ORDER BY (ASC and DESC)
   - At least 1 sub-query
   ============================================================================ */

-- Query 2.1: Using Column/Table Aliases, WHERE with LIKE & AND, ORDER BY ASC
SELECT 
    c.customerID AS [Customer ID],
    c.customername AS [Customer Name],
    c.phone AS [Contact Phone],
    c.address AS [Location]
FROM Customers AS c
WHERE c.address LIKE '%Cairo%' 
  AND c.email IS NOT NULL
ORDER BY c.customername ASC;

-- Query 2.2: Using Aliases, WHERE with BETWEEN & IN, ORDER BY DESC
SELECT 
    me.equipmentID AS [Equipment ID],
    me.serialnumber AS [Serial Number],
    me.daily_rental AS [Daily Rate (EGP)],
    me.availabilitystatus AS [Status]
FROM medical_equipment AS me
WHERE me.daily_rental BETWEEN 400.00 AND 2500.00
  AND me.availabilitystatus IN ('AVAILABLE', 'RENTED')
ORDER BY me.daily_rental DESC;

-- Query 2.3: Using Aliases, WHERE with OR, ORDER BY ASC & DESC
SELECT 
    p.paymentID AS [Payment ID],
    p.rentalID AS [Rental ID],
    p.amount AS [Paid Amount],
    p.paymentmethod AS [Method],
    p.paymentstatus AS [Status]
FROM Payments AS p
WHERE p.paymentmethod = 'Bank Transfer' 
   OR p.amount >= 15000.00
ORDER BY p.paymentstatus ASC, p.amount DESC;

-- Query 2.4: Sub-query (Retrieve equipment priced above the average daily rental rate)
SELECT 
    equipmentID,
    serialnumber,
    daily_rental,
    availabilitystatus
FROM medical_equipment
WHERE daily_rental > (
    SELECT AVG(daily_rental) 
    FROM medical_equipment
)
ORDER BY daily_rental DESC;
GO


/* ============================================================================
   PART 3: Joins
   - 1 query for each join type: INNER, LEFT, RIGHT, FULL OUTER JOIN (4 total)
   - At least 1 query joining 3 tables
   ============================================================================ */

-- Query 3.1: INNER JOIN (3 Tables: Customers, Rentals, Payments)
SELECT 
    c.customername AS [Customer],
    r.rentalID AS [Rental ID],
    r.startdate AS [Start Date],
    r.enddate AS [End Date],
    p.amount AS [Payment Amount],
    p.paymentstatus AS [Payment Status]
FROM Customers AS c
INNER JOIN Rentals AS r ON c.customerID = r.customerID
INNER JOIN Payments AS p ON r.rentalID = p.rentalID;

-- Query 3.2: LEFT JOIN (All customers and any rentals they have placed)
SELECT 
    c.customerID,
    c.customername,
    r.rentalID,
    r.rentalstatus
FROM Customers AS c
LEFT JOIN Rentals AS r ON c.customerID = r.customerID;

-- Query 3.3: RIGHT JOIN (All equipment and any maintenance records logged for them)
SELECT 
    m.maintenanceID,
    m.maintenanceDate,
    m.Cost,
    me.equipmentID,
    me.serialnumber
FROM Maintenance AS m
RIGHT JOIN medical_equipment AS me ON m.equipmentID = me.equipmentID;

-- Query 3.4: FULL OUTER JOIN (All categories and all medical equipment)
SELECT 
    ec.categoryID,
    ec.categoryname,
    me.equipmentID,
    me.serialnumber,
    me.daily_rental
FROM Equipment_categories AS ec
FULL OUTER JOIN medical_equipment AS me ON ec.categoryID = me.categoryID;
GO


/* ============================================================================
   PART 4: Aggregation & Grouping
   - Use all 5 aggregate functions at least once: COUNT, SUM, AVG, MAX, MIN
   - At least 1 query with GROUP BY
   - At least 1 query with HAVING
   ============================================================================ */

-- Query 4.1: All 5 Aggregate Functions (COUNT, SUM, AVG, MAX, MIN) on Equipment Daily Rates
SELECT 
    COUNT(equipmentID) AS [Total Equipment Count],
    SUM(daily_rental) AS [Total Daily Rate Value],
    AVG(daily_rental) AS [Average Daily Rate],
    MAX(daily_rental) AS [Highest Daily Rate],
    MIN(daily_rental) AS [Lowest Daily Rate]
FROM medical_equipment;

-- Query 4.2: GROUP BY with COUNT & SUM (Total payments and revenue per payment method)
SELECT 
    paymentmethod AS [Payment Method],
    COUNT(paymentID) AS [Number of Transactions],
    SUM(amount) AS [Total Revenue]
FROM Payments
GROUP BY paymentmethod;

-- Query 4.3: GROUP BY with HAVING (Categories having average daily rental > 500 EGP)
SELECT 
    ec.categoryname AS [Category Name],
    COUNT(me.equipmentID) AS [Equipment Count],
    AVG(me.daily_rental) AS [Avg Category Rate]
FROM Equipment_categories AS ec
INNER JOIN medical_equipment AS me ON ec.categoryID = me.categoryID
GROUP BY ec.categoryname
HAVING AVG(me.daily_rental) > 500.00;
GO


/* ============================================================================
   PART 5: Views
   - Create at least 2 views (1 on a single table, 1 using JOIN or GROUP BY)
   - SELECT from both views
   - DROP one of the views
   ============================================================================ */

-- View 5.1: Single-table View (Available medical equipment ready for rent)
CREATE VIEW vw_AvailableEquipment AS
SELECT 
    equipmentID,
    serialnumber,
    daily_rental,
    condition
FROM medical_equipment
WHERE availabilitystatus = 'AVAILABLE';
GO

-- View 5.2: Multi-table JOIN View (Active & Completed Rentals Summary)
CREATE VIEW vw_CustomerRentalSummary AS
SELECT 
    c.customername AS [Customer Name],
    c.phone AS [Phone],
    r.rentalID AS [Rental ID],
    r.startdate AS [Start Date],
    r.enddate AS [End Date],
    r.rentalstatus AS [Rental Status],
    p.amount AS [Amount Paid]
FROM Customers AS c
INNER JOIN Rentals AS r ON c.customerID = r.customerID
INNER JOIN Payments AS p ON r.rentalID = p.rentalID;
GO

-- SELECT from both Views
SELECT * FROM vw_AvailableEquipment;
SELECT * FROM vw_CustomerRentalSummary;
GO

-- DROP one of the Views
DROP VIEW vw_AvailableEquipment;
GO
