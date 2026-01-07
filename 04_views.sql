-- ====================================================
-- Retail Banking Transaction Analysis System
-- Reporting Views Creation
-- ====================================================
-- This script creates reusable views for common reporting needs
-- Views provide abstraction and simplify complex queries
--
-- Execute: psql -U postgres -d banking_db -f 04_views.sql
-- Or in psql: \i 04_views.sql
-- ====================================================

-- Drop views if they exist (for clean setup)
DROP VIEW IF EXISTS customer_summary_view CASCADE;
DROP VIEW IF EXISTS branch_transaction_summary_view CASCADE;

-- ====================================================
-- VIEW 1: customer_summary_view
-- ====================================================
-- Purpose: Customer-level aggregation showing:
--   - Total accounts per customer
--   - Total balance across all accounts
--   - Transaction count and volume
--   - Average account balance
--
-- Usage: SELECT * FROM customer_summary_view ORDER BY total_balance DESC;

CREATE VIEW customer_summary_view AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.phone,
    c.registration_date,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT a.branch_id) AS branches_used,
    ROUND(SUM(CASE WHEN a.status = 'Active' THEN a.balance ELSE 0 END), 2) AS total_balance,
    ROUND(AVG(CASE WHEN a.status = 'Active' THEN a.balance ELSE NULL END), 2) AS avg_account_balance,
    COUNT(t.transaction_id) AS total_transactions,
    COUNT(CASE WHEN t.status = 'Success' THEN 1 END) AS successful_transactions,
    ROUND(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 2) AS total_transaction_volume,
    ROUND(AVG(CASE WHEN t.status = 'Success' THEN t.amount ELSE NULL END), 2) AS avg_transaction_amount,
    MAX(t.transaction_date) AS last_transaction_date
FROM customer c
LEFT JOIN account a ON c.customer_id = a.customer_id
LEFT JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY 
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    c.registration_date;

COMMENT ON VIEW customer_summary_view IS 
'Customer-level summary view showing account and transaction statistics per customer';

-- ====================================================
-- VIEW 2: branch_transaction_summary_view
-- ====================================================
-- Purpose: Branch-level transaction statistics showing:
--   - Total accounts and customers per branch
--   - Transaction count and volume
--   - Average transaction amounts
--   - Branch performance metrics
--
-- Usage: SELECT * FROM branch_transaction_summary_view ORDER BY total_volume DESC;

CREATE VIEW branch_transaction_summary_view AS
SELECT 
    b.branch_id,
    b.branch_name,
    b.branch_city,
    b.branch_state,
    b.established_date,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT a.customer_id) AS unique_customers,
    ROUND(SUM(CASE WHEN a.status = 'Active' THEN a.balance ELSE 0 END), 2) AS total_deposits,
    COUNT(t.transaction_id) AS total_transactions,
    COUNT(CASE WHEN t.status = 'Success' THEN 1 END) AS successful_transactions,
    COUNT(CASE WHEN t.status = 'Failed' THEN 1 END) AS failed_transactions,
    COUNT(CASE WHEN t.status = 'Pending' THEN 1 END) AS pending_transactions,
    ROUND(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 2) AS total_volume,
    ROUND(AVG(CASE WHEN t.status = 'Success' THEN t.amount ELSE NULL END), 2) AS avg_transaction_amount,
    ROUND(MIN(CASE WHEN t.status = 'Success' THEN t.amount ELSE NULL END), 2) AS min_transaction_amount,
    ROUND(MAX(CASE WHEN t.status = 'Success' THEN t.amount ELSE NULL END), 2) AS max_transaction_amount,
    CASE 
        WHEN COUNT(t.transaction_id) > 0 
        THEN ROUND(100.0 * COUNT(CASE WHEN t.status = 'Success' THEN 1 END) / COUNT(t.transaction_id), 2)
        ELSE 0 
    END AS success_rate_percent,
    MAX(t.transaction_date) AS last_transaction_date
FROM branch b
LEFT JOIN account a ON b.branch_id = a.branch_id
LEFT JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY 
    b.branch_id,
    b.branch_name,
    b.branch_city,
    b.branch_state,
    b.established_date;

COMMENT ON VIEW branch_transaction_summary_view IS 
'Branch-level summary view showing account and transaction statistics per branch';

-- ====================================================
-- ADDITIONAL VIEWS (Optional but useful)
-- ====================================================

-- View 3: Account Transaction Summary
-- Shows transaction statistics per account
DROP VIEW IF EXISTS account_transaction_summary_view CASCADE;

CREATE VIEW account_transaction_summary_view AS
SELECT 
    a.account_id,
    a.account_type,
    a.balance,
    a.status AS account_status,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.branch_name,
    COUNT(t.transaction_id) AS transaction_count,
    COUNT(CASE WHEN t.status = 'Success' THEN 1 END) AS successful_count,
    COUNT(CASE WHEN t.status = 'Failed' THEN 1 END) AS failed_count,
    ROUND(SUM(CASE WHEN t.status = 'Success' AND t.transaction_type IN ('Deposit', 'Interest') THEN t.amount ELSE 0 END), 2) AS total_deposits,
    ROUND(SUM(CASE WHEN t.status = 'Success' AND t.transaction_type IN ('Withdrawal', 'Transfer') THEN t.amount ELSE 0 END), 2) AS total_withdrawals,
    ROUND(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 2) AS net_transaction_amount,
    MIN(t.transaction_date) AS first_transaction_date,
    MAX(t.transaction_date) AS last_transaction_date
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
LEFT JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY 
    a.account_id,
    a.account_type,
    a.balance,
    a.status,
    c.first_name,
    c.last_name,
    b.branch_name;

COMMENT ON VIEW account_transaction_summary_view IS 
'Account-level summary view showing transaction statistics per account';

-- View 4: Monthly Transaction Summary
-- Shows transaction trends by month
DROP VIEW IF EXISTS monthly_transaction_summary_view CASCADE;

CREATE VIEW monthly_transaction_summary_view AS
SELECT 
    DATE_TRUNC('month', transaction_date) AS transaction_month,
    transaction_type,
    COUNT(*) AS transaction_count,
    COUNT(CASE WHEN status = 'Success' THEN 1 END) AS successful_count,
    COUNT(CASE WHEN status = 'Failed' THEN 1 END) AS failed_count,
    ROUND(SUM(CASE WHEN status = 'Success' THEN amount ELSE 0 END), 2) AS total_amount,
    ROUND(AVG(CASE WHEN status = 'Success' THEN amount ELSE NULL END), 2) AS avg_amount,
    ROUND(MIN(CASE WHEN status = 'Success' THEN amount ELSE NULL END), 2) AS min_amount,
    ROUND(MAX(CASE WHEN status = 'Success' THEN amount ELSE NULL END), 2) AS max_amount
FROM bank_transaction
GROUP BY 
    DATE_TRUNC('month', transaction_date),
    transaction_type;

COMMENT ON VIEW monthly_transaction_summary_view IS 
'Monthly transaction summary view showing trends by month and transaction type';

-- ====================================================
-- VERIFICATION QUERIES
-- ====================================================
-- Run these to verify views are created and working

-- List all views
-- SELECT table_name FROM information_schema.views 
-- WHERE table_schema = 'public';

-- Test customer_summary_view
-- SELECT * FROM customer_summary_view 
-- ORDER BY total_balance DESC 
-- LIMIT 10;

-- Test branch_transaction_summary_view
-- SELECT * FROM branch_transaction_summary_view 
-- ORDER BY total_volume DESC;

-- Test account_transaction_summary_view
-- SELECT * FROM account_transaction_summary_view 
-- WHERE account_status = 'Active'
-- ORDER BY transaction_count DESC 
-- LIMIT 20;

-- Test monthly_transaction_summary_view
-- SELECT * FROM monthly_transaction_summary_view 
-- ORDER BY transaction_month DESC, transaction_type;

-- ====================================================
-- END OF VIEWS SCRIPT
-- ====================================================
-- Created Views:
-- 1. customer_summary_view - Customer-level aggregations
-- 2. branch_transaction_summary_view - Branch-level statistics
-- 3. account_transaction_summary_view - Account-level statistics (bonus)
-- 4. monthly_transaction_summary_view - Monthly trends (bonus)
-- ====================================================
