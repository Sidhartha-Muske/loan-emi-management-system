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
