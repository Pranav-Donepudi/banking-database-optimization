-- ====================================================
-- Retail Banking Transaction Analysis System
-- Index Creation and Query Optimization
-- ====================================================
-- This script demonstrates query optimization through indexing
-- Shows EXPLAIN (ANALYZE, BUFFERS) before and after index creation
--
-- Execute: psql -U postgres -d banking_db -f 05_indexes_explain.sql
-- Or in psql: \i 05_indexes_explain.sql
-- ====================================================

-- ====================================================
-- BASELINE: EXPLAIN QUERIES WITHOUT INDEXES
-- ====================================================
-- First, let's see the execution plans before creating indexes
-- This establishes a baseline for comparison

\echo '========================================'
\echo 'BASELINE: Query Plans WITHOUT Indexes'
\echo '========================================'

-- Query 1: Join Account with Customer
\echo ''
\echo 'Query 1: Join Account with Customer (baseline)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    a.account_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    a.account_type,
    a.balance
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
WHERE a.status = 'Active'
ORDER BY a.balance DESC
LIMIT 20;

-- Query 2: Filter transactions by account_id
\echo ''
\echo 'Query 2: Filter transactions by account_id (baseline)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date
FROM bank_transaction t
WHERE t.account_id = 10
  AND t.status = 'Success'
ORDER BY t.transaction_date DESC
LIMIT 10;

-- Query 3: Date range query on transactions
\echo ''
\echo 'Query 3: Date range query on transactions (baseline)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.account_id,
    t.amount,
    t.transaction_date
FROM bank_transaction t
WHERE t.transaction_date >= '2022-01-01'
  AND t.transaction_date < '2023-01-01'
  AND t.status = 'Success'
ORDER BY t.transaction_date DESC;

-- Query 4: Join with branch filtering
\echo ''
\echo 'Query 4: Join Account with Branch (baseline)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    b.branch_name,
    COUNT(a.account_id) AS account_count,
    SUM(a.balance) AS total_balance
FROM branch b
INNER JOIN account a ON b.branch_id = a.branch_id
WHERE a.status = 'Active'
GROUP BY b.branch_id, b.branch_name;

-- ====================================================
-- INDEX CREATION
-- ====================================================
-- Creating indexes to optimize the queries above

\echo ''
\echo '========================================'
\echo 'CREATING INDEXES'
\echo '========================================'

-- Index 1: Foreign key index on account.customer_id
-- Purpose: Speed up joins between account and customer tables
CREATE INDEX idx_account_customer_id ON account(customer_id);

COMMENT ON INDEX idx_account_customer_id IS 
'Index on foreign key customer_id to optimize joins with customer table';

-- Index 2: Foreign key index on account.branch_id
-- Purpose: Speed up joins between account and branch tables
CREATE INDEX idx_account_branch_id ON account(branch_id);

COMMENT ON INDEX idx_account_branch_id IS 
'Index on foreign key branch_id to optimize joins with branch table';

-- Index 3: Foreign key index on bank_transaction.account_id
-- Purpose: Speed up joins and filters on transaction-account relationship
CREATE INDEX idx_transaction_account_id ON bank_transaction(account_id);

COMMENT ON INDEX idx_transaction_account_id IS 
'Index on foreign key account_id to optimize joins and filters on transactions';

-- Index 4: Index on transaction_date
-- Purpose: Optimize date range queries and sorting by date
CREATE INDEX idx_transaction_date ON bank_transaction(transaction_date);

COMMENT ON INDEX idx_transaction_date IS 
'Index on transaction_date to optimize date range queries and ORDER BY date';

-- Index 5: Composite index on (account_id, transaction_date)
-- Purpose: Optimize queries filtering by account and sorting by date
-- This is a covering index for "recent transactions for account" queries
CREATE INDEX idx_transaction_account_date ON bank_transaction(account_id, transaction_date);

COMMENT ON INDEX idx_transaction_account_date IS 
'Composite index on (account_id, transaction_date) for account-specific date queries';

-- Index 6: Index on status columns (for filtering)
-- Purpose: Optimize queries filtering by account or transaction status
CREATE INDEX idx_account_status ON account(status) WHERE status = 'Active';

COMMENT ON INDEX idx_account_status IS 
'Partial index on account status (Active only) to optimize active account queries';

CREATE INDEX idx_transaction_status ON bank_transaction(status) WHERE status = 'Success';

COMMENT ON INDEX idx_transaction_status IS 
'Partial index on transaction status (Success only) to optimize successful transaction queries';

-- Index 7: Index on account_type (for grouping and filtering)
-- Purpose: Optimize queries grouping or filtering by account type
CREATE INDEX idx_account_type ON account(account_type);

COMMENT ON INDEX idx_account_type IS 
'Index on account_type to optimize grouping and filtering by account type';

-- ====================================================
-- POST-INDEX: EXPLAIN QUERIES WITH INDEXES
-- ====================================================
-- Now let's see the execution plans after creating indexes
-- Compare these with the baseline to see improvements

\echo ''
\echo '========================================'
\echo 'POST-INDEX: Query Plans WITH Indexes'
\echo '========================================'

-- Query 1: Join Account with Customer (with index)
\echo ''
\echo 'Query 1: Join Account with Customer (with indexes)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    a.account_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    a.account_type,
    a.balance
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
WHERE a.status = 'Active'
ORDER BY a.balance DESC
LIMIT 20;

-- Query 2: Filter transactions by account_id (with composite index)
\echo ''
\echo 'Query 2: Filter transactions by account_id (with composite index)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date
FROM bank_transaction t
WHERE t.account_id = 10
  AND t.status = 'Success'
ORDER BY t.transaction_date DESC
LIMIT 10;

-- Query 3: Date range query (with date index)
\echo ''
\echo 'Query 3: Date range query on transactions (with date index)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.account_id,
    t.amount,
    t.transaction_date
FROM bank_transaction t
WHERE t.transaction_date >= '2022-01-01'
  AND t.transaction_date < '2023-01-01'
  AND t.status = 'Success'
ORDER BY t.transaction_date DESC;

-- Query 4: Join with branch (with branch_id index)
\echo ''
\echo 'Query 4: Join Account with Branch (with indexes)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    b.branch_name,
    COUNT(a.account_id) AS account_count,
    SUM(a.balance) AS total_balance
FROM branch b
INNER JOIN account a ON b.branch_id = a.branch_id
WHERE a.status = 'Active'
GROUP BY b.branch_id, b.branch_name;

-- ====================================================
-- ADDITIONAL OPTIMIZATION DEMONSTRATIONS
-- ====================================================

-- Query 5: Demonstrate composite index benefit
\echo ''
\echo 'Query 5: Account transactions with date filter (composite index)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date
FROM bank_transaction t
WHERE t.account_id = 25
  AND t.transaction_date >= '2021-01-01'
  AND t.status = 'Success'
ORDER BY t.transaction_date DESC;

-- Query 6: Aggregation with indexes
\echo ''
\echo 'Query 6: Branch transaction summary (with indexes)'
\echo '----------------------------------------'
EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    b.branch_name,
    COUNT(t.transaction_id) AS transaction_count,
    SUM(t.amount) AS total_volume
FROM branch b
INNER JOIN account a ON b.branch_id = a.branch_id
INNER JOIN bank_transaction t ON a.account_id = t.account_id
WHERE t.status = 'Success'
  AND t.transaction_date >= '2022-01-01'
GROUP BY b.branch_id, b.branch_name
ORDER BY total_volume DESC;

-- ====================================================
-- INDEX INFORMATION QUERIES
-- ====================================================
-- Useful queries to inspect created indexes

\echo ''
\echo '========================================'
\echo 'INDEX INFORMATION'
\echo '========================================'

-- List all indexes
SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- Index size information
SELECT 
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY pg_relation_size(indexrelid) DESC;

-- Index usage statistics (run after some queries)
SELECT 
    schemaname,
    tablename,
    indexrelname AS index_name,
    idx_scan AS index_scans,
    idx_tup_read AS tuples_read,
    idx_tup_fetch AS tuples_fetched
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;

-- ====================================================
-- OPTIONAL: SCALE DATA FOR MORE DRAMATIC RESULTS
-- ====================================================
-- Uncomment the section below to multiply transaction data
-- This makes index benefits more visible in EXPLAIN output

/*
\echo ''
\echo '========================================'
\echo 'SCALING DATA (Optional)'
\echo '========================================'
\echo 'Multiplying transaction data to show clearer index benefits...'

-- Insert additional transactions by duplicating and modifying existing ones
INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description)
SELECT 
    account_id,
    transaction_type,
    amount * (0.8 + RANDOM() * 0.4), -- Vary amount slightly
    transaction_date + (RANDOM() * 365 || ' days')::INTERVAL, -- Spread over a year
    status,
    description || ' (duplicate)'
FROM bank_transaction
WHERE transaction_id <= 100; -- Duplicate first 100 transactions

-- Repeat to get more data
INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description)
SELECT 
    account_id,
    transaction_type,
    amount * (0.8 + RANDOM() * 0.4),
    transaction_date + (RANDOM() * 365 || ' days')::INTERVAL,
    status,
    description || ' (duplicate)'
FROM bank_transaction
WHERE transaction_id BETWEEN 101 AND 200;

-- Update statistics for query planner
ANALYZE bank_transaction;
ANALYZE account;
ANALYZE customer;
ANALYZE branch;

\echo 'Data scaling complete. Re-run EXPLAIN queries to see improved index benefits.'
*/

-- ====================================================
-- EXPLANATION OF EXPECTED RESULTS
-- ====================================================
-- 
-- BEFORE INDEXES:
-- - Seq Scan on account/customer/bank_transaction tables
-- - Higher execution time
-- - More buffer reads (disk I/O)
-- - Nested Loop joins may be slower
--
-- AFTER INDEXES:
-- - Index Scan or Index Only Scan instead of Seq Scan
-- - Lower execution time
-- - Fewer buffer reads (less disk I/O)
-- - Hash Join or Merge Join may be used (faster for larger datasets)
-- - Composite index enables Index-Only Scan for matching queries
--
-- KEY OBSERVATIONS:
-- 1. Foreign key indexes speed up joins significantly
-- 2. Date indexes enable efficient range queries
-- 3. Composite indexes support multi-column filters and sorting
-- 4. Partial indexes (WHERE clause) are smaller and faster for specific filters
-- 5. Index size vs. benefit trade-off (more indexes = more storage, faster queries)
--
-- ====================================================
-- END OF INDEXES AND OPTIMIZATION SCRIPT
-- ====================================================