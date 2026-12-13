
USE medical_rentalEQ;
GO

-- ==================== PART 1: Modifying Data ====================

INSERT INTO Customers
(customername, phone, email, address)
VALUES
('Al-Amal Hospital', '01011111111', 'amal@gmail.com', 'Nasr City, Cairo'),
('Dr. Tarek Mahmoud Clinic', '01022222222', 'tarek@gmail.com', 'Heliopolis, Cairo'),
('Nile Care Medical Center', '01033333333', 'nilecare@gmail.com', 'Maadi, Cairo'),
('Shifa Specialty Hospital', '01044444444', 'shifa@gmail.com', 'Giza, Egypt'),
('Dr. Sara Hassan', '01055555555', 'sara@gmail.com', 'New Cairo'),
('Future Rehab Center', '01066666666', 'future@gmail.com', '6th October, Giza');
GO

INSERT INTO Equipment_categories
(categoryname)
VALUES
('Respiratory & ICU'),
('Diagnostic Imaging'),
('Patient Monitoring'),
('Mobility & Rehabilitation'),
('Surgical Equipment');
GO

INSERT INTO medical_equipment
(categoryID, serialnumber, daily_rental, availabilitystatus, condition)
VALUES
(1, 'SN-VENT-1001', 1500, 'RENTED', 'GOOD'),
(1, 'SN-OXY-1002', 450, 'AVAILABLE', 'GOOD'),
(2, 'SN-ULTRA-2001', 2200, 'RENTED', 'GOOD'),
(3, 'SN-ECG-3001', 600, 'AVAILABLE', 'FAIR'),
(4, 'SN-WHEEL-4001', 150, 'UNDER MAINTENANCE', 'FAIR'),
(5, 'SN-SUCT-5001', 500, 'AVAILABLE', 'GOOD');
GO

INSERT INTO Rentals
(customerID, rentalDate, startdate, enddate, rentalstatus)
VALUES
(1, '2026-10-01', '2026-10-02', '2026-10-12', 'COMPLETED'),
(2, '2026-10-10', '2026-10-11', '2026-10-20', 'ACTIVE'),
(3, '2026-10-15', '2026-10-16', '2026-10-25', 'ACTIVE'),
(4, '2026-10-18', '2026-10-20', '2026-10-30', 'PENDING'),
(5, '2026-10-20', '2026-10-21', '2026-10-24', 'CANCELED'),
(1, '2026-10-22', '2026-10-23', '2026-11-05', 'PENDING');
GO

INSERT INTO Rental_details
(rentalID, equipmentID, quantity)
VALUES
(1, 1, 2),
(1, 4, 3),
(2, 3, 1),
(3, 1, 1),
(4, 2, 4),
(6, 6, 2);
GO

INSERT INTO Payments
(rentalID, paymentdate, amount, paymentmethod, paymentstatus)
VALUES
(1, '2026-10-02', 48000, 'Bank Transfer', 'Paid'),
(2, '2026-10-11', 19800, 'Card', 'Paid'),
(3, '2026-10-16', 13500, 'Cash', 'Paid'),
(4, '2026-10-18', 18000, 'Bank Transfer', 'Pending'),
(5, '2026-10-20', 1800, 'Cash', 'Failed'),
(6, '2026-10-22', 13000, 'Card', 'Pending');
GO

INSERT INTO Maintenance
(equipmentID, maintenanceDate, Description, Cost, MaintenanceStatus)
VALUES
(5, '2026-10-05', 'Wheelchair brake and frame calibration', 350, 'In Progress'),
(4, '2026-09-15', 'ECG lead sensor replacement', 800, 'Completed'),
(1, '2026-08-20', 'Ventilator filter and valve servicing', 1200, 'Completed'),
(3, '2026-09-01', 'Ultrasound probe testing', 950, 'Completed'),
(2, '2026-10-25', 'Routine oxygen concentrator check', 250, 'Pending'),
(6, '2026-10-26', 'Suction pump pressure check', 300, 'Pending');
GO

UPDATE Rentals
SET rentalstatus = 'ACTIVE'
WHERE rentalID = 4 AND rentalstatus = 'PENDING';
GO

UPDATE medical_equipment
SET daily_rental = daily_rental * 1.10
WHERE categoryID = 1;
GO

DELETE FROM Payments
WHERE paymentstatus = 'Failed' AND rentalID = 5;
GO

DELETE FROM Rentals
WHERE rentalstatus = 'CANCELED' AND rentalID = 5;
GO

SELECT *
INTO Equipment_categories_Backup
FROM Equipment_categories;
GO

TRUNCATE TABLE Equipment_categories_Backup;
GO


-- ==================== PART 2: SELECT & Subqueries ====================

SELECT
    customername AS Customer,
    phone AS Phone,
    email AS Email,
    address AS Address
FROM Customers
WHERE address LIKE '%Cairo%'
AND email IS NOT NULL
ORDER BY customername ASC;
GO

SELECT
    equipmentID AS Equipment_ID,
    serialnumber AS Serial_Number,
    daily_rental AS Daily_Rental,
    availabilitystatus AS Status
FROM medical_equipment
WHERE daily_rental BETWEEN 400 AND 2500
AND availabilitystatus IN ('AVAILABLE', 'RENTED')
ORDER BY daily_rental DESC;
GO

SELECT
    paymentID AS Payment_ID,
    rentalID AS Rental_ID,
    amount AS Amount,
    paymentmethod AS Method,
    paymentstatus AS Status
FROM Payments
WHERE paymentmethod = 'Bank Transfer'
OR amount >= 15000
ORDER BY paymentstatus ASC, amount DESC;
GO

SELECT
    equipmentID,
    serialnumber,
    daily_rental
FROM medical_equipment
WHERE daily_rental > (
    SELECT AVG(daily_rental)
    FROM medical_equipment
)
ORDER BY daily_rental DESC;
GO


-- ==================== PART 3: Joins ====================

SELECT
    c.customername,
    r.rentalID,
    r.rentalstatus,
    p.amount,
    p.paymentstatus
FROM Customers c
INNER JOIN Rentals r
    ON c.customerID = r.customerID
INNER JOIN Payments p
    ON r.rentalID = p.rentalID;
GO

SELECT
    c.customername,
    r.rentalID,
    r.rentalstatus
FROM Customers c
LEFT JOIN Rentals r
    ON c.customerID = r.customerID;
GO

SELECT
    e.equipmentID,
    e.serialnumber,
    m.maintenanceDate,
    m.MaintenanceStatus
FROM Maintenance m
RIGHT JOIN medical_equipment e
    ON m.equipmentID = e.equipmentID;
GO

SELECT
    c.categoryID,
    c.categoryname,
    e.equipmentID,
    e.serialnumber
FROM Equipment_categories c
FULL OUTER JOIN medical_equipment e
    ON c.categoryID = e.categoryID;
GO


-- ==================== PART 4: Aggregation ====================

SELECT
    COUNT(*) AS Total_Equipment,
    SUM(daily_rental) AS Total_Rental_Value,
    AVG(daily_rental) AS Average_Rental,
    MAX(daily_rental) AS Highest_Rental,
    MIN(daily_rental) AS Lowest_Rental
FROM medical_equipment;
GO

SELECT
    paymentmethod,
    COUNT(*) AS Total_Payments,
    SUM(amount) AS Total_Amount
FROM Payments
GROUP BY paymentmethod;
GO

SELECT
    c.categoryname,
    COUNT(e.equipmentID) AS Equipment_Count,
    AVG(e.daily_rental) AS Average_Rental
FROM Equipment_categories c
INNER JOIN medical_equipment e
    ON c.categoryID = e.categoryID
GROUP BY c.categoryname
HAVING AVG(e.daily_rental) > 500;
GO


-- ==================== PART 5: Views ====================

CREATE VIEW vw_AvailableEquipment AS
SELECT
    equipmentID,
    serialnumber,
    daily_rental,
    condition
FROM medical_equipment
WHERE availabilitystatus = 'AVAILABLE';
GO

SELECT *
FROM vw_AvailableEquipment;
GO

CREATE VIEW vw_CustomerRentalSummary AS
SELECT
    c.customername,
    c.phone,
    r.rentalID,
    r.startdate,
    r.enddate,
    r.rentalstatus,
    p.amount
FROM Customers c
INNER JOIN Rentals r
    ON c.customerID = r.customerID
INNER JOIN Payments p
    ON r.rentalID = p.rentalID
WHERE r.rentalstatus IN ('ACTIVE', 'COMPLETED');
GO

SELECT *
FROM vw_CustomerRentalSummary;
GO

DROP VIEW vw_AvailableEquipment;
GO
