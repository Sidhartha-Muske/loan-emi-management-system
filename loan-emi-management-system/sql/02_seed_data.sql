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
