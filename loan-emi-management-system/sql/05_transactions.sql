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
