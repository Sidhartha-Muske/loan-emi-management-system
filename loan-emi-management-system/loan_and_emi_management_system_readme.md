# Loan and EMI Management System (MySQL 8.x)

A normalized, enterprise-grade relational database project built with **MySQL 8.x** for managing borrowers, bank branches, loan officers, loan products, applications, disbursed loans, Equated Monthly Installment (EMI) schedules, and repayments.

---

## Features

- **Normalized Relational Schema (8 Tables):** Enforces primary keys, foreign keys, `UNIQUE` constraints, and `CHECK` constraints across the entire lending lifecycle.
- **Role & KYC Validation:** Tracks customer PAN numbers, credit scores (300–900), and branch/officer availability (`ACTIVE`, `ON_LEAVE`, `INACTIVE`).
- **Automated Business Rules (Triggers):**
  - Blocks loan application assignments to inactive or on-leave officers.
  - Prevents loan disbursal unless the application status is `APPROVED`.
  - Automatically updates an EMI installment's status to `PAID` when a payment is recorded.
- **Reporting Views:** Ready-to-query dashboards for overdue collections (`Overdue_EMIs_Dashboard`) and branch-wise disbursal summaries (`Branch_Performance_View`).
- **Stored Procedures:** Reusable routines for retrieving loan repayment schedules (`GetLoanEMISchedule`) and calculating remaining payable balances (`GetOutstandingBalance`).
- **ACID Transactions:** Demonstrates atomic loan approval/disbursal and payment recording with `START TRANSACTION`, `SAVEPOINT`, `ROLLBACK`, and `COMMIT`.

---

## Project Structure

```text
loan-emi-management-system/
├── sql/
│   ├── 01_schema.sql                    # Database & 8 table definitions with constraints
│   ├── 02_seed_data.sql                 # Sample seed data & DML operations
│   ├── 03_queries_joins_subqueries.sql  # Analytical SELECT queries, joins & subqueries
│   ├── 04_views_procedures_triggers.sql # Views, stored procedures & triggers
│   └── 05_transactions.sql              # ACID transaction, SAVEPOINT & ROLLBACK demos
├── loan_emi_full_project.sql            # All-in-one combined SQL script
├── .gitignore
└── README.md
```

---

## Database Schema Overview

| Table | Primary Key | Description |
| :--- | :--- | :--- |
| `Customer` | `customer_id` | Borrower profiles, unique PAN, contact details, and credit score (300–900) |
| `Branch` | `branch_id` | Bank branch locations, managers, and unique IFSC codes |
| `Loan_Officer` | `officer_id` | Officers mapped to branches with experience and availability status |
| `Loan_Product` | `product_id` | Loan categories (Home, Personal, Auto, Education), interest rates, and limits |
| `Loan_Application` | `application_id` | Customer loan requests linked to product and reviewing officer |
| `Loan` | `loan_id` | Disbursed loans (1:1 with `Loan_Application`) with principal and EMI amount |
| `EMI_Schedule` | `emi_id` | Monthly installments with principal/interest split and `PENDING`/`PAID`/`OVERDUE` state |
| `Payment` | `payment_id` | Repayment records (1:1 with `EMI_Schedule`) with mode, ref ID, and late fees |

---

## Prerequisites

- **MySQL 8.x** (Server + CLI or MySQL Workbench)
- **Git** (optional, for version control)
- **VS Code** with *MySQL Shell for VS Code* or *SQLTools* (optional)

---

## How to Run the Project

### Option 1: Command Line (Step-by-Step)

Run the scripts from inside the project folder in this exact dependency order (`01` → `02` → `04` → `03` → `05`):

```bash
# 1. Create database (LoanEMIDB) and tables
mysql -u root -p < sql/01_schema.sql

# 2. Insert initial sample data and DML operations
mysql -u root -p < sql/02_seed_data.sql

# 3. Create views, stored procedures, and triggers
mysql -u root -p < sql/04_views_procedures_triggers.sql

# 4. Run analytical queries, joins, and subqueries
mysql -u root -p < sql/03_queries_joins_subqueries.sql

# 5. Execute ACID transaction examples
mysql -u root -p < sql/05_transactions.sql
```

### Option 2: Command Line (All-in-One)

```bash
mysql -u root -p < loan_emi_full_project.sql
```

### Option 3: MySQL Workbench

1. Connect to your local MySQL 8.x server.
2. Go to **File → Open SQL Script...** and execute the files in order:
   1. `sql/01_schema.sql`
   2. `sql/02_seed_data.sql`
   3. `sql/04_views_procedures_triggers.sql`
   4. `sql/03_queries_joins_subqueries.sql`
   5. `sql/05_transactions.sql`
3. Refresh the **Schemas** panel and verify `LoanEMIDB` appears with all 8 tables.

---

## Sample Usage

```sql
USE LoanEMIDB;

-- View all overdue EMIs and days elapsed
SELECT * FROM Overdue_EMIs_Dashboard;

-- View branch-wise disbursal totals
SELECT * FROM Branch_Performance_View;

-- Fetch full repayment history for Loan ID 1
CALL GetLoanEMISchedule(1);

-- Calculate remaining unpaid balance for Loan ID 1
CALL GetOutstandingBalance(1, @balance);
SELECT @balance AS remaining_payable_amount;
```

---

## Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit: Loan and EMI Management System SQL project"
git branch -M main
git remote add origin https://github.com/<your-username>/<your-repo-name>.git
git push -u origin main
```

---

## License

This project is open for educational and portfolio use.