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
