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
