-- ====================================================
-- Retail Banking Transaction Analysis System
-- Schema Creation Script
-- ====================================================
-- This script creates all sequences, tables, and constraints
-- for the banking database system.
-- 
-- Execute: psql -U postgres -d banking_db -f 01_schema.sql
-- Or in psql: \i 01_schema.sql
-- ====================================================

-- Drop existing objects if they exist (for clean setup)
DROP TABLE IF EXISTS bank_transaction CASCADE;
DROP TABLE IF EXISTS account CASCADE;
DROP TABLE IF EXISTS customer CASCADE;
DROP TABLE IF EXISTS branch CASCADE;

DROP SEQUENCE IF EXISTS seq_branch_id CASCADE;
DROP SEQUENCE IF EXISTS seq_customer_id CASCADE;
DROP SEQUENCE IF EXISTS seq_account_id CASCADE;
DROP SEQUENCE IF EXISTS seq_transaction_id CASCADE;

-- ====================================================
-- SEQUENCES
-- ====================================================
-- Sequences provide auto-incrementing primary keys
-- They are thread-safe and database-controlled

CREATE SEQUENCE seq_branch_id
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

CREATE SEQUENCE seq_customer_id
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

CREATE SEQUENCE seq_account_id
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

CREATE SEQUENCE seq_transaction_id
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- ====================================================
-- TABLE: branch
-- ====================================================
-- Stores bank branch information
-- Relationship: One branch has many accounts (1:M)

CREATE TABLE branch (
    branch_id INTEGER PRIMARY KEY DEFAULT NEXTVAL('seq_branch_id'),
    branch_name VARCHAR(100) NOT NULL,
    branch_city VARCHAR(50) NOT NULL,
    branch_state VARCHAR(50) NOT NULL,
    established_date DATE NOT NULL
);

COMMENT ON TABLE branch IS 'Bank branch information';
COMMENT ON COLUMN branch.branch_id IS 'Unique branch identifier (auto-generated)';
COMMENT ON COLUMN branch.branch_name IS 'Name of the branch';
COMMENT ON COLUMN branch.branch_city IS 'City where branch is located';
COMMENT ON COLUMN branch.branch_state IS 'State/Province where branch is located';
COMMENT ON COLUMN branch.established_date IS 'Date when branch was established';

-- ====================================================
-- TABLE: customer
-- ====================================================
-- Stores customer personal information
-- Relationship: One customer has many accounts (1:M)

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY DEFAULT NEXTVAL('seq_customer_id'),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    date_of_birth DATE NOT NULL,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

COMMENT ON TABLE customer IS 'Customer personal information';
COMMENT ON COLUMN customer.customer_id IS 'Unique customer identifier (auto-generated)';
COMMENT ON COLUMN customer.first_name IS 'Customer first name';
COMMENT ON COLUMN customer.last_name IS 'Customer last name';
COMMENT ON COLUMN customer.email IS 'Customer email address (unique)';
COMMENT ON COLUMN customer.phone IS 'Customer contact phone number';
COMMENT ON COLUMN customer.date_of_birth IS 'Customer date of birth';
COMMENT ON COLUMN customer.registration_date IS 'Date when customer registered';

-- ====================================================
-- TABLE: account
-- ====================================================
-- Stores account information linking customers to branches
-- Relationships: 
--   - Many accounts belong to one customer (M:1)
--   - Many accounts belong to one branch (M:1)

CREATE TABLE account (
    account_id INTEGER PRIMARY KEY DEFAULT NEXTVAL('seq_account_id'),
    customer_id INTEGER NOT NULL,
    branch_id INTEGER NOT NULL,
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('Savings', 'Checking', 'Fixed Deposit')),
    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0),
    opened_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(10) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Closed', 'Suspended')),
    CONSTRAINT fk_account_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_account_branch FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE RESTRICT
);

COMMENT ON TABLE account IS 'Account information linking customers to branches';
COMMENT ON COLUMN account.account_id IS 'Unique account identifier (auto-generated)';
COMMENT ON COLUMN account.customer_id IS 'Foreign key to customer table';
COMMENT ON COLUMN account.branch_id IS 'Foreign key to branch table';
COMMENT ON COLUMN account.account_type IS 'Type of account: Savings, Checking, or Fixed Deposit';
COMMENT ON COLUMN account.balance IS 'Current account balance (must be >= 0)';
COMMENT ON COLUMN account.opened_date IS 'Date when account was opened';
COMMENT ON COLUMN account.status IS 'Account status: Active, Closed, or Suspended';

-- ====================================================
-- TABLE: bank_transaction
-- ====================================================
-- Stores all financial transactions
-- Relationship: Many transactions belong to one account (M:1)

CREATE TABLE bank_transaction (
    transaction_id INTEGER PRIMARY KEY DEFAULT NEXTVAL('seq_transaction_id'),
    account_id INTEGER NOT NULL,
    transaction_type VARCHAR(20) NOT NULL CHECK (transaction_type IN ('Deposit', 'Withdrawal', 'Transfer', 'Interest')),
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(10) NOT NULL DEFAULT 'Success' CHECK (status IN ('Success', 'Failed', 'Pending')),
    description VARCHAR(255),
    CONSTRAINT fk_transaction_account FOREIGN KEY (account_id) REFERENCES account(account_id) ON DELETE RESTRICT
);

COMMENT ON TABLE bank_transaction IS 'All financial transactions';
COMMENT ON COLUMN bank_transaction.transaction_id IS 'Unique transaction identifier (auto-generated)';
COMMENT ON COLUMN bank_transaction.account_id IS 'Foreign key to account table';
COMMENT ON COLUMN bank_transaction.transaction_type IS 'Type of transaction: Deposit, Withdrawal, Transfer, or Interest';
COMMENT ON COLUMN bank_transaction.amount IS 'Transaction amount (must be > 0)';
COMMENT ON COLUMN bank_transaction.transaction_date IS 'Timestamp when transaction occurred';
COMMENT ON COLUMN bank_transaction.status IS 'Transaction status: Success, Failed, or Pending';
COMMENT ON COLUMN bank_transaction.description IS 'Optional transaction description';

-- ====================================================
-- VERIFICATION QUERIES
-- ====================================================
-- Run these after schema creation to verify setup

-- List all tables
-- SELECT table_name FROM information_schema.tables 
-- WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- List all sequences
-- SELECT sequence_name FROM information_schema.sequences 
-- WHERE sequence_schema = 'public';

-- List all foreign keys
-- SELECT 
--     tc.table_name, 
--     kcu.column_name, 
--     ccu.table_name AS foreign_table_name,
--     ccu.column_name AS foreign_column_name 
-- FROM information_schema.table_constraints AS tc 
-- JOIN information_schema.key_column_usage AS kcu
--   ON tc.constraint_name = kcu.constraint_name
-- JOIN information_schema.constraint_column_usage AS ccu
--   ON ccu.constraint_name = tc.constraint_name
-- WHERE tc.constraint_type = 'FOREIGN KEY';

-- ====================================================
-- END OF SCHEMA SCRIPT
-- ====================================================

