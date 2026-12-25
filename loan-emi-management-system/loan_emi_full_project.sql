-- ============================================================
-- Loan and EMI Management System (MySQL 8.x)
-- File: 01_schema.sql
-- Purpose: Create database, tables, keys, and constraints
-- ============================================================

CREATE DATABASE IF NOT EXISTS LoanEMIDB;
USE LoanEMIDB;

-- 1. Customer Table
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    pan_number VARCHAR(10) NOT NULL UNIQUE,
    city VARCHAR(50) NOT NULL,
    credit_score INT NOT NULL,
    registered_date DATE DEFAULT (CURRENT_DATE),
    CHECK (credit_score BETWEEN 300 AND 900)
);

-- 2. Branch Table
CREATE TABLE Branch (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(80) NOT NULL UNIQUE,
    city VARCHAR(50) NOT NULL,
    manager_name VARCHAR(100) NOT NULL,
    ifsc_code VARCHAR(15) NOT NULL UNIQUE
);

-- 3. Loan Officer Table
CREATE TABLE Loan_Officer (
    officer_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_id INT NOT NULL,
    officer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    experience_years INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id),
    CHECK (experience_years >= 0),
    CHECK (status IN ('ACTIVE', 'ON_LEAVE', 'INACTIVE'))
);

-- 4. Loan Product Table
CREATE TABLE Loan_Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255),
    interest_rate DECIMAL(5,2) NOT NULL,
    max_tenure_months INT NOT NULL,
    max_amount DECIMAL(14,2) NOT NULL,
    CHECK (interest_rate > 0),
    CHECK (max_tenure_months > 0),
    CHECK (max_amount > 0)
);

-- 5. Loan Application Table
CREATE TABLE Loan_Application (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    officer_id INT NOT NULL,
    requested_amount DECIMAL(14,2) NOT NULL,
    tenure_months INT NOT NULL,
    application_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    applied_date DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES Loan_Product(product_id),
    FOREIGN KEY (officer_id) REFERENCES Loan_Officer(officer_id),
    CHECK (requested_amount > 0),
    CHECK (tenure_months > 0),
    CHECK (application_status IN ('PENDING', 'APPROVED', 'REJECTED'))
);

-- 6. Loan Table
CREATE TABLE Loan (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    application_id INT NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    principal_amount DECIMAL(14,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    tenure_months INT NOT NULL,
    emi_amount DECIMAL(12,2) NOT NULL,
    disbursed_date DATE DEFAULT (CURRENT_DATE),
    loan_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    FOREIGN KEY (application_id) REFERENCES Loan_Application(application_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES Loan_Product(product_id),
    CHECK (principal_amount > 0),
    CHECK (emi_amount > 0),
    CHECK (loan_status IN ('ACTIVE', 'CLOSED', 'DEFAULTED'))
);

-- 7. EMI Schedule Table
CREATE TABLE EMI_Schedule (
    emi_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    installment_number INT NOT NULL,
    due_date DATE NOT NULL,
    principal_component DECIMAL(12,2) NOT NULL,
    interest_component DECIMAL(12,2) NOT NULL,
    total_emi DECIMAL(12,2) NOT NULL,
    emi_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (loan_id) REFERENCES Loan(loan_id) ON DELETE CASCADE,
    UNIQUE (loan_id, installment_number),
    CHECK (installment_number > 0),
    CHECK (emi_status IN ('PENDING', 'PAID', 'OVERDUE'))
);

-- 8. Payment Table
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    emi_id INT NOT NULL UNIQUE,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount_paid DECIMAL(12,2) NOT NULL,
    payment_mode VARCHAR(20) NOT NULL,
    transaction_ref VARCHAR(50) NOT NULL UNIQUE,
    late_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (emi_id) REFERENCES EMI_Schedule(emi_id) ON DELETE CASCADE,
    CHECK (amount_paid > 0),
    CHECK (late_fee >= 0),
    CHECK (payment_mode IN ('UPI', 'NEFT', 'AUTO_DEBIT', 'CARD'))
);

-- ============================================================
-- Loan and EMI Management System (MySQL 8.x)
-- File: 02_seed_data.sql
-- Purpose: Insert initial sample data and DML operations
-- ============================================================

USE LoanEMIDB;

-- 1. Customers
INSERT INTO Customer (full_name, email, phone, pan_number, city, credit_score) VALUES
('Ananya Sharma', 'ananya@gmail.com', '9876501001', 'ABCDE1234F', 'Hyderabad', 785),
('Vikram Reddy', 'vikram@gmail.com', '9876501002', 'BCDEF2345G', 'Secunderabad', 720),
('Meera Nair', 'meera@gmail.com', '9876501003', 'CDEFG3456H', 'Bengaluru', 810),
('Rohan Verma', 'rohan@gmail.com', '9876501004', 'DEFGH4567J', 'Hyderabad', 640),
('Karthik Rao', 'karthik@gmail.com', '9876501005', 'EFGHI5678K', 'Kukatpally', 755);

-- 2. Branches
INSERT INTO Branch (branch_name, city, manager_name, ifsc_code) VALUES
('Banjara Hills Main', 'Hyderabad', 'Rajesh Kumar', 'FINB0001001'),
('Gachibowli Tech Hub', 'Hyderabad', 'Sneha Patel', 'FINB0001002'),
('Indiranagar Branch', 'Bengaluru', 'Arvind Menon', 'FINB0002001');

-- 3. Loan Officers
INSERT INTO Loan_Officer (branch_id, officer_name, email, phone, experience_years, status) VALUES
(1, 'Siddharth Jain', 'sid.jain@finbank.com', '9876520001', 6, 'ACTIVE'),
(1, 'Pooja Hegde', 'pooja.h@finbank.com', '9876520002', 3, 'ACTIVE'),
(2, 'Manish Tiwari', 'manish.t@finbank.com', '9876520003', 8, 'ACTIVE'),
(3, 'Neha Gupta', 'neha.g@finbank.com', '9876520004', 4, 'ON_LEAVE');

-- 4. Loan Products
INSERT INTO Loan_Product (product_name, description, interest_rate, max_tenure_months, max_amount) VALUES
('Home Loan', 'Residential property purchase or construction', 8.50, 240, 15000000.00),
('Personal Loan', 'Unsecured personal expenses', 11.75, 60, 2000000.00),
('Auto Loan', 'New or certified pre-owned vehicles', 9.20, 84, 3500000.00),
('Education Loan', 'Higher education tuition and living costs', 7.90, 120, 5000000.00);

-- 5. Loan Applications
INSERT INTO Loan_Application (customer_id, product_id, officer_id, requested_amount, tenure_months, application_status, applied_date) VALUES
(1, 2, 1, 300000.00, 12, 'APPROVED', '2026-10-01'),
(2, 3, 3, 600000.00, 24, 'APPROVED', '2026-10-10'),
(3, 1, 1, 4500000.00, 120, 'PENDING', '2026-12-01'),
(4, 2, 2, 500000.00, 36, 'REJECTED', '2026-11-15'),
(5, 4, 3, 1000000.00, 48, 'APPROVED', '2026-11-01');

-- 6. Disbursed Loans
INSERT INTO Loan (application_id, customer_id, product_id, principal_amount, interest_rate, tenure_months, emi_amount, disbursed_date, loan_status) VALUES
(1, 1, 2, 300000.00, 11.75, 12, 26620.00, '2026-10-05', 'ACTIVE'),
(2, 2, 3, 600000.00, 9.20, 24, 27468.00, '2026-10-15', 'ACTIVE'),
(5, 5, 4, 1000000.00, 7.90, 48, 24365.00, '2026-11-05', 'ACTIVE');

-- 7. Sample EMI Schedule Records
INSERT INTO EMI_Schedule (loan_id, installment_number, due_date, principal_component, interest_component, total_emi, emi_status) VALUES
(1, 1, '2026-11-05', 23682.50, 2937.50, 26620.00, 'PAID'),
(1, 2, '2026-12-05', 23914.39, 2705.61, 26620.00, 'PAID'),
(1, 3, '2027-01-05', 24148.55, 2471.45, 26620.00, 'PENDING'),
(2, 1, '2026-11-15', 22868.00, 4600.00, 27468.00, 'PAID'),
(2, 2, '2026-12-15', 23043.32, 4424.68, 27468.00, 'OVERDUE'),
(3, 1, '2026-12-05', 17781.67, 6583.33, 24365.00, 'PENDING');

-- 8. Payments
INSERT INTO Payment (emi_id, payment_date, amount_paid, payment_mode, transaction_ref, late_fee) VALUES
(1, '2026-11-04 10:15:00', 26620.00, 'AUTO_DEBIT', 'TXN20261104001', 0.00),
(2, '2026-12-05 14:22:00', 26620.00, 'UPI', 'TXN20261205002', 0.00),
(4, '2026-11-16 09:40:00', 27968.00, 'NEFT', 'TXN20261116003', 500.00);

-- Real-World DML Operations
INSERT INTO Customer (full_name, email, phone, pan_number, city, credit_score)
VALUES ('Farhan Ali', 'farhan@gmail.com', '9876501006', 'FGHIJ6789L', 'Hyderabad', 765);

INSERT INTO Loan_Application (customer_id, product_id, officer_id, requested_amount, tenure_months)
VALUES (6, 3, 1, 800000.00, 36);

UPDATE Loan_Officer SET status = 'ON_LEAVE' WHERE officer_id = 2;

DELETE FROM Loan_Application WHERE application_id = 4 AND application_status = 'REJECTED';

-- ============================================================
-- Loan and EMI Management System (MySQL 8.x)
-- File: 04_views_procedures_triggers.sql
-- Purpose: Views, Stored Procedures, and Triggers
-- ============================================================

USE LoanEMIDB;

-- Views
CREATE OR REPLACE VIEW Overdue_EMIs_Dashboard AS
SELECT e.emi_id, l.loan_id, c.full_name, c.phone, lp.product_name,
       e.installment_number, e.due_date, e.total_emi,
       DATEDIFF(CURRENT_DATE, e.due_date) AS days_overdue
FROM EMI_Schedule e
JOIN Loan l ON e.loan_id = l.loan_id
JOIN Customer c ON l.customer_id = c.customer_id
JOIN Loan_Product lp ON l.product_id = lp.product_id
WHERE e.emi_status = 'OVERDUE';

CREATE OR REPLACE VIEW Branch_Performance_View AS
SELECT b.branch_id, b.branch_name, b.city,
       COUNT(l.loan_id) AS total_loans_disbursed,
       COALESCE(SUM(l.principal_amount), 0) AS total_amount_disbursed
FROM Branch b
LEFT JOIN Loan_Officer lo ON b.branch_id = lo.branch_id
LEFT JOIN Loan_Application la ON lo.officer_id = la.officer_id
LEFT JOIN Loan l ON la.application_id = l.application_id
GROUP BY b.branch_id, b.branch_name, b.city;

-- Stored Procedures
DELIMITER //
CREATE PROCEDURE GetLoanEMISchedule(IN p_loan_id INT)
BEGIN
    SELECT e.installment_number, e.due_date, e.principal_component,
           e.interest_component, e.total_emi, e.emi_status,
           p.payment_date, p.payment_mode, p.late_fee
    FROM EMI_Schedule e
    LEFT JOIN Payment p ON e.emi_id = p.emi_id
    WHERE e.loan_id = p_loan_id
    ORDER BY e.installment_number ASC;
END //

CREATE PROCEDURE GetOutstandingBalance(IN p_loan_id INT, OUT p_balance DECIMAL(14,2))
BEGIN
    SELECT COALESCE(SUM(total_emi), 0.00) INTO p_balance
    FROM EMI_Schedule
    WHERE loan_id = p_loan_id
      AND emi_status IN ('PENDING', 'OVERDUE');
END //
DELIMITER ;

-- Triggers
DELIMITER //
CREATE TRIGGER ValidateOfficerBeforeApplication
BEFORE INSERT ON Loan_Application
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM Loan_Officer WHERE officer_id = NEW.officer_id;
    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot assign application: Loan officer is not ACTIVE.';
    END IF;
END //

CREATE TRIGGER ValidateApprovedApplicationBeforeLoan
BEFORE INSERT ON Loan
FOR EACH ROW
BEGIN
    DECLARE v_app_status VARCHAR(20);
    SELECT application_status INTO v_app_status
    FROM Loan_Application WHERE application_id = NEW.application_id;
    IF v_app_status <> 'APPROVED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loan cannot be disbursed unless application_status is APPROVED.';
    END IF;
END //

CREATE TRIGGER MarkEMIPaidAfterPayment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    UPDATE EMI_Schedule
    SET emi_status = 'PAID'
    WHERE emi_id = NEW.emi_id;
END //
DELIMITER ;

-- ============================================================
-- Loan and EMI Management System (MySQL 8.x)
-- File: 03_queries_joins_subqueries.sql
-- Purpose: Analytical SELECT queries, Joins, and Subqueries
-- ============================================================

USE LoanEMIDB;

-- SELECT Queries
SELECT emi_id, loan_id, installment_number, due_date, total_emi
FROM EMI_Schedule
WHERE emi_status = 'OVERDUE'
ORDER BY due_date ASC;

SELECT application_status, COUNT(*) AS total_applications
FROM Loan_Application
GROUP BY application_status;

SELECT officer_id, officer_name, experience_years, status
FROM Loan_Officer
WHERE experience_years >= 4 AND status = 'ACTIVE';

SELECT SUM(principal_amount) AS total_disbursed,
       ROUND(AVG(interest_rate), 2) AS avg_interest_rate
FROM Loan;

SELECT customer_id, full_name, credit_score, city
FROM Customer
WHERE credit_score >= 750 AND city LIKE '%Hyderabad%';

-- Multi-Table Joins
SELECT l.loan_id, c.full_name, lp.product_name,
       l.principal_amount, l.emi_amount, l.loan_status,
       lo.officer_name AS approved_by
FROM Loan l
INNER JOIN Customer c ON l.customer_id = c.customer_id
INNER JOIN Loan_Product lp ON l.product_id = lp.product_id
INNER JOIN Loan_Application la ON l.application_id = la.application_id
INNER JOIN Loan_Officer lo ON la.officer_id = lo.officer_id;

SELECT c.customer_id, c.full_name, c.email
FROM Customer c
LEFT JOIN Loan l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

SELECT e.loan_id, e.installment_number, e.due_date, e.total_emi, e.emi_status,
       p.payment_date, p.payment_mode, p.late_fee
FROM EMI_Schedule e
LEFT JOIN Payment p ON e.emi_id = p.emi_id
ORDER BY e.loan_id, e.installment_number;

-- Subqueries
SELECT loan_id, customer_id, principal_amount
FROM Loan
WHERE principal_amount > (SELECT AVG(principal_amount) FROM Loan);

SELECT customer_id, full_name, phone
FROM Customer
WHERE customer_id IN (
    SELECT DISTINCT l.customer_id
    FROM Loan l
    JOIN EMI_Schedule e ON l.loan_id = e.loan_id
    WHERE e.emi_status = 'OVERDUE'
);

SELECT l.loan_id, p.payment_date, p.amount_paid, p.payment_mode
FROM Loan l
JOIN EMI_Schedule e ON l.loan_id = e.loan_id
JOIN Payment p ON e.emi_id = p.emi_id
WHERE p.payment_date = (
    SELECT MAX(p2.payment_date)
    FROM EMI_Schedule e2
    JOIN Payment p2 ON e2.emi_id = p2.emi_id
    WHERE e2.loan_id = l.loan_id
);

-- ============================================================
-- Loan and EMI Management System (MySQL 8.x)
-- File: 05_transactions.sql
-- Purpose: ACID Transactions, SAVEPOINT, and ROLLBACK examples
-- ============================================================

USE LoanEMIDB;

-- Scenario 1: Atomically approve an application and disburse the loan
START TRANSACTION;

UPDATE Loan_Application
SET application_status = 'APPROVED'
WHERE application_id = 3;

INSERT INTO Loan (application_id, customer_id, product_id, principal_amount, interest_rate, tenure_months, emi_amount, loan_status)
VALUES (3, 3, 1, 4500000.00, 8.50, 120, 55794.00, 'ACTIVE');

COMMIT;

-- Scenario 2: Record an overdue payment with SAVEPOINT
START TRANSACTION;

INSERT INTO Payment (emi_id, amount_paid, payment_mode, transaction_ref, late_fee)
VALUES (5, 27968.00, 'UPI', 'TXN20261225009', 500.00);

SAVEPOINT after_payment_insert;

-- Rollback optional downstream changes back to savepoint
ROLLBACK TO SAVEPOINT after_payment_insert;

COMMIT;
