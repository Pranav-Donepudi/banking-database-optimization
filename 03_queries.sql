-- ====================================================
-- Retail Banking Transaction Analysis System
-- SQL Query Demonstrations
-- ====================================================
-- This script demonstrates various SQL concepts:
-- 1. Inner Joins
-- 2. Left Outer Joins
-- 3. Subqueries (EXISTS, IN, FROM clause, correlated)
-- 4. Aggregations and GROUP BY with HAVING
-- 5. Set Operations (UNION, INTERSECT, EXCEPT)
--
-- Execute: psql -U postgres -d banking_db -f 03_queries.sql
-- Or in psql: \i 03_queries.sql
-- ====================================================

-- ====================================================
-- SECTION 1: INNER JOINS
-- ====================================================
-- Inner joins return only matching records from both tables

-- Query 1.1: List all accounts with customer names and branch names
-- Demonstrates: Multiple table INNER JOIN
SELECT 
    a.account_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.branch_name,
    b.branch_city,
    a.account_type,
    a.balance,
    a.status
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE a.status = 'Active'
ORDER BY a.balance DESC
LIMIT 20;

-- Query 1.2: Show transactions with account details and customer information
-- Demonstrates: Three-table INNER JOIN
SELECT 
    t.transaction_id,
    t.transaction_date,
    t.transaction_type,
    t.amount,
    t.status,
    a.account_type,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.branch_name
FROM bank_transaction t
INNER JOIN account a ON t.account_id = a.account_id
INNER JOIN customer c ON a.customer_id = c.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE t.status = 'Success'
ORDER BY t.transaction_date DESC
LIMIT 30;

-- Query 1.3: Find active accounts with their branch location and customer email
-- Demonstrates: INNER JOIN with WHERE conditions
SELECT 
    a.account_id,
    a.account_type,
    a.balance,
    c.email,
    c.phone,
    b.branch_name || ', ' || b.branch_city || ', ' || b.branch_state AS branch_address
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE a.status = 'Active'
  AND a.balance > 10000
ORDER BY a.balance DESC;

-- Query 1.4: List customers who have Fixed Deposit accounts
-- Demonstrates: INNER JOIN with specific condition
SELECT DISTINCT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    a.account_id,
    a.balance AS fd_balance,
    a.opened_date
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
WHERE a.account_type = 'Fixed Deposit'
  AND a.status = 'Active'
ORDER BY a.balance DESC;

-- ====================================================
-- SECTION 2: LEFT OUTER JOINS
-- ====================================================
-- Left outer joins return all records from left table,
-- even if there's no match in the right table

-- Query 2.1: List all customers and their accounts (including customers with no accounts)
-- Demonstrates: LEFT OUTER JOIN to find customers without accounts
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    COUNT(a.account_id) AS account_count,
    COALESCE(SUM(a.balance), 0) AS total_balance
FROM customer c
LEFT OUTER JOIN account a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY account_count ASC, customer_name;

-- Query 2.2: Show all branches and their account counts (including branches with no accounts)
-- Demonstrates: LEFT OUTER JOIN with aggregation
SELECT 
    b.branch_id,
    b.branch_name,
    b.branch_city,
    b.branch_state,
    COUNT(a.account_id) AS account_count,
    COALESCE(SUM(a.balance), 0) AS total_balance,
    COALESCE(AVG(a.balance), 0) AS avg_balance
FROM branch b
LEFT OUTER JOIN account a ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name, b.branch_city, b.branch_state
ORDER BY account_count DESC;

-- Query 2.3: Find accounts with transaction history (including accounts with no transactions)
-- Demonstrates: LEFT OUTER JOIN to identify accounts without transactions
SELECT 
    a.account_id,
    a.account_type,
    a.balance,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(t.transaction_id) AS transaction_count,
    COALESCE(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 0) AS total_transaction_amount
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
LEFT OUTER JOIN bank_transaction t ON a.account_id = t.account_id
WHERE a.status = 'Active'
GROUP BY a.account_id, a.account_type, a.balance, c.first_name, c.last_name
ORDER BY transaction_count ASC, a.account_id;

-- Query 2.4: List all customers with their registration date and first account opening date
-- Demonstrates: LEFT OUTER JOIN to find customers who haven't opened accounts yet
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.registration_date,
    MIN(a.opened_date) AS first_account_date,
    CASE 
        WHEN MIN(a.opened_date) IS NULL THEN 'No accounts opened'
        ELSE EXTRACT(DAY FROM (MIN(a.opened_date) - c.registration_date)) || ' days'
    END AS days_to_first_account
FROM customer c
LEFT OUTER JOIN account a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.registration_date
ORDER BY c.registration_date DESC;

-- ====================================================
-- SECTION 3: SUBQUERIES
-- ====================================================

-- Query 3.1: Find customers who have at least one transaction above $5000
-- Demonstrates: EXISTS subquery
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email
FROM customer c
WHERE EXISTS (
    SELECT 1
    FROM account a
    INNER JOIN bank_transaction t ON a.account_id = t.account_id
    WHERE a.customer_id = c.customer_id
      AND t.amount > 5000
      AND t.status = 'Success'
)
ORDER BY c.customer_id;

-- Query 3.2: List accounts that have transactions in the last 6 months
-- Demonstrates: IN subquery
SELECT 
    a.account_id,
    a.account_type,
    a.balance,
    c.first_name || ' ' || c.last_name AS customer_name
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
WHERE a.account_id IN (
    SELECT DISTINCT account_id
    FROM bank_transaction
    WHERE transaction_date >= CURRENT_DATE - INTERVAL '6 months'
      AND status = 'Success'
)
AND a.status = 'Active'
ORDER BY a.account_id;

-- Query 3.3: Calculate average transaction amount per account type
-- Demonstrates: Subquery in FROM clause (derived table)
SELECT 
    account_type,
    COUNT(*) AS transaction_count,
    ROUND(AVG(avg_amount), 2) AS overall_avg_transaction_amount,
    ROUND(MIN(avg_amount), 2) AS min_avg_amount,
    ROUND(MAX(avg_amount), 2) AS max_avg_amount
FROM (
    SELECT 
        a.account_type,
        AVG(t.amount) AS avg_amount
    FROM bank_transaction t
    INNER JOIN account a ON t.account_id = a.account_id
    WHERE t.status = 'Success'
    GROUP BY a.account_type, t.account_id
) AS account_type_avg
GROUP BY account_type
ORDER BY overall_avg_transaction_amount DESC;

-- Query 3.4: Find accounts with balance above their branch's average balance
-- Demonstrates: Correlated subquery
SELECT 
    a.account_id,
    a.account_type,
    a.balance,
    b.branch_name,
    (
        SELECT ROUND(AVG(a2.balance), 2)
        FROM account a2
        WHERE a2.branch_id = a.branch_id
          AND a2.status = 'Active'
    ) AS branch_avg_balance
FROM account a
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE a.balance > (
    SELECT AVG(a2.balance)
    FROM account a2
    WHERE a2.branch_id = a.branch_id
      AND a2.status = 'Active'
)
AND a.status = 'Active'
ORDER BY a.branch_id, a.balance DESC;

-- Query 3.5: Find customers who have accounts in multiple branches
-- Demonstrates: Subquery with HAVING
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT a.branch_id) AS branch_count,
    STRING_AGG(DISTINCT b.branch_name, ', ') AS branch_names
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(DISTINCT a.branch_id) > 1
ORDER BY branch_count DESC, customer_name;

-- Query 3.6: List transactions that are above the average transaction amount for that account
-- Demonstrates: Correlated subquery with aggregation
SELECT 
    t.transaction_id,
    t.account_id,
    t.transaction_type,
    t.amount,
    t.transaction_date,
    (
        SELECT ROUND(AVG(t2.amount), 2)
        FROM bank_transaction t2
        WHERE t2.account_id = t.account_id
          AND t2.status = 'Success'
    ) AS account_avg_transaction
FROM bank_transaction t
WHERE t.amount > (
    SELECT AVG(t2.amount)
    FROM bank_transaction t2
    WHERE t2.account_id = t.account_id
      AND t2.status = 'Success'
)
AND t.status = 'Success'
ORDER BY t.account_id, t.amount DESC
LIMIT 50;

-- ====================================================
-- SECTION 4: AGGREGATIONS AND GROUP BY
-- ====================================================

-- Query 4.1: Total transaction volume per branch
-- Demonstrates: GROUP BY with SUM aggregation
SELECT 
    b.branch_id,
    b.branch_name,
    b.branch_city,
    COUNT(t.transaction_id) AS transaction_count,
    COUNT(CASE WHEN t.status = 'Success' THEN 1 END) AS successful_transactions,
    ROUND(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 2) AS total_volume,
    ROUND(AVG(CASE WHEN t.status = 'Success' THEN t.amount ELSE NULL END), 2) AS avg_transaction_amount
FROM branch b
INNER JOIN account a ON b.branch_id = a.branch_id
INNER JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY b.branch_id, b.branch_name, b.branch_city
ORDER BY total_volume DESC;

-- Query 4.2: Average account balance by account type
-- Demonstrates: GROUP BY with multiple aggregate functions
SELECT 
    account_type,
    COUNT(*) AS account_count,
    ROUND(AVG(balance), 2) AS avg_balance,
    ROUND(MIN(balance), 2) AS min_balance,
    ROUND(MAX(balance), 2) AS max_balance,
    ROUND(SUM(balance), 2) AS total_balance
FROM account
WHERE status = 'Active'
GROUP BY account_type
ORDER BY avg_balance DESC;

-- Query 4.3: Count of transactions per customer
-- Demonstrates: GROUP BY with JOIN and COUNT
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT a.account_id) AS account_count,
    COUNT(t.transaction_id) AS total_transactions,
    COUNT(CASE WHEN t.status = 'Success' THEN 1 END) AS successful_transactions,
    COUNT(CASE WHEN t.status = 'Failed' THEN 1 END) AS failed_transactions
FROM customer c
LEFT JOIN account a ON c.customer_id = a.customer_id
LEFT JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(t.transaction_id) > 0
ORDER BY total_transactions DESC
LIMIT 30;

-- Query 4.4: Monthly transaction summary
-- Demonstrates: GROUP BY with date functions
SELECT 
    DATE_TRUNC('month', transaction_date) AS transaction_month,
    transaction_type,
    COUNT(*) AS transaction_count,
    ROUND(SUM(CASE WHEN status = 'Success' THEN amount ELSE 0 END), 2) AS total_amount,
    ROUND(AVG(CASE WHEN status = 'Success' THEN amount ELSE NULL END), 2) AS avg_amount
FROM bank_transaction
GROUP BY DATE_TRUNC('month', transaction_date), transaction_type
ORDER BY transaction_month DESC, transaction_type;

-- Query 4.5: Customers with total balance above $50,000
-- Demonstrates: GROUP BY with HAVING clause
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(a.account_id) AS account_count,
    ROUND(SUM(a.balance), 2) AS total_balance,
    ROUND(AVG(a.balance), 2) AS avg_balance
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(a.balance) > 50000
ORDER BY total_balance DESC;

-- Query 4.6: Branch performance: accounts and transactions
-- Demonstrates: Complex GROUP BY with multiple aggregations
SELECT 
    b.branch_name,
    b.branch_city,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT a.customer_id) AS unique_customers,
    ROUND(SUM(a.balance), 2) AS total_deposits,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END), 2) AS transaction_volume
FROM branch b
LEFT JOIN account a ON b.branch_id = a.branch_id AND a.status = 'Active'
LEFT JOIN bank_transaction t ON a.account_id = t.account_id
GROUP BY b.branch_id, b.branch_name, b.branch_city
ORDER BY total_deposits DESC;

-- Query 4.7: Transaction type distribution per account type
-- Demonstrates: GROUP BY with multiple dimensions
SELECT 
    a.account_type,
    t.transaction_type,
    COUNT(*) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_amount,
    ROUND(AVG(t.amount), 2) AS avg_amount
FROM account a
INNER JOIN bank_transaction t ON a.account_id = t.account_id
WHERE t.status = 'Success'
GROUP BY a.account_type, t.transaction_type
ORDER BY a.account_type, total_amount DESC;

-- ====================================================
-- SECTION 5: SET OPERATIONS
-- ====================================================

-- Query 5.1: Combine customers from New York and Los Angeles branches
-- Demonstrates: UNION operation
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.branch_city,
    'NY/LA Customer' AS customer_category
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE b.branch_city = 'New York'
  AND a.status = 'Active'

UNION

SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.branch_city,
    'NY/LA Customer' AS customer_category
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
INNER JOIN branch b ON a.branch_id = b.branch_id
WHERE b.branch_city = 'Los Angeles'
  AND a.status = 'Active'
ORDER BY customer_name;

-- Query 5.2: Find account types that exist in multiple branches
-- Demonstrates: INTERSECT operation (accounts that are both Savings in one branch and Checking in another)
-- Note: This is a simplified example - in practice, we'd look for account types present in multiple branches
SELECT account_type
FROM account
WHERE branch_id IN (1, 2, 3)
  AND status = 'Active'

INTERSECT

SELECT account_type
FROM account
WHERE branch_id IN (4, 5, 6)
  AND status = 'Active';

-- Query 5.3: Find branches with no transactions in the last 3 months
-- Demonstrates: EXCEPT operation
SELECT branch_id, branch_name, branch_city
FROM branch

EXCEPT

SELECT DISTINCT b.branch_id, b.branch_name, b.branch_city
FROM branch b
INNER JOIN account a ON b.branch_id = a.branch_id
INNER JOIN bank_transaction t ON a.account_id = t.account_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '3 months'
ORDER BY branch_name;

-- Query 5.4: Customers with only Savings accounts vs customers with only Checking accounts
-- Demonstrates: UNION with different categories
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    'Savings Only' AS account_category
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
WHERE a.account_type = 'Savings'
  AND a.status = 'Active'
  AND NOT EXISTS (
      SELECT 1 FROM account a2 
      WHERE a2.customer_id = c.customer_id 
        AND a2.account_type != 'Savings' 
        AND a2.status = 'Active'
  )

UNION

SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    'Checking Only' AS account_category
FROM customer c
INNER JOIN account a ON c.customer_id = a.customer_id
WHERE a.account_type = 'Checking'
  AND a.status = 'Active'
  AND NOT EXISTS (
      SELECT 1 FROM account a2 
      WHERE a2.customer_id = c.customer_id 
        AND a2.account_type != 'Checking' 
        AND a2.status = 'Active'
  )
ORDER BY customer_name;

-- Query 5.5: All unique transaction types and account types combination
-- Demonstrates: UNION ALL (keeps duplicates if any)
SELECT 
    'Transaction Type' AS category_type,
    transaction_type AS type_name,
    COUNT(*) AS count
FROM bank_transaction
GROUP BY transaction_type

UNION ALL

SELECT 
    'Account Type' AS category_type,
    account_type AS type_name,
    COUNT(*) AS count
FROM account
WHERE status = 'Active'
GROUP BY account_type
ORDER BY category_type, type_name;

-- ====================================================
-- END OF QUERY DEMONSTRATIONS
-- ====================================================
-- These queries demonstrate:
-- - Inner joins (multiple tables, various conditions)
-- - Left outer joins (finding missing relationships)
-- - Subqueries (EXISTS, IN, FROM clause, correlated)
-- - Aggregations (COUNT, SUM, AVG, MIN, MAX)
-- - GROUP BY and HAVING
-- - Set operations (UNION, INTERSECT, EXCEPT)
-- ====================================================
