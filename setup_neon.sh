#!/bin/bash

# Neon Database Setup Script
# This script runs all SQL scripts against your Neon database

# ====================================================
# CONFIGURATION
# ====================================================
# Replace <pw> with your actual Neon database password
# Or set NEON_CONNECTION_STRING environment variable

if [ -z "$NEON_CONNECTION_STRING" ]; then
    echo "Please set NEON_CONNECTION_STRING environment variable, or edit this script."
    echo ""
    echo "Example:"
    echo "  export NEON_CONNECTION_STRING='postgresql://user:pass@host/db?sslmode=require'"
    echo "  ./setup_neon.sh"
    echo ""
    echo "Or edit this script and replace <pw> with your password."
    exit 1
fi

CONN_STR="$NEON_CONNECTION_STRING"

# If password is in script (not recommended for production), uncomment and set:
# CONN_STR='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

# ====================================================
# SETUP
# ====================================================

echo "=========================================="
echo "Neon Database Setup"
echo "=========================================="
echo ""

# Test connection first
echo "Testing connection..."
psql "$CONN_STR" -c "SELECT version();" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "ERROR: Cannot connect to database. Please check your connection string."
    exit 1
fi
echo "✓ Connection successful!"
echo ""

# Run scripts in order
echo "Running SQL scripts..."
echo ""

echo "1. Creating schema..."
psql "$CONN_STR" -f 01_schema.sql
if [ $? -eq 0 ]; then
    echo "✓ Schema created"
else
    echo "✗ Schema creation failed"
    exit 1
fi
echo ""

echo "2. Inserting sample data..."
psql "$CONN_STR" -f 02_inserts.sql
if [ $? -eq 0 ]; then
    echo "✓ Sample data inserted"
else
    echo "✗ Data insertion failed"
    exit 1
fi
echo ""

echo "3. Creating views..."
psql "$CONN_STR" -f 04_views.sql
if [ $? -eq 0 ]; then
    echo "✓ Views created"
else
    echo "✗ View creation failed"
    exit 1
fi
echo ""

echo "4. Creating indexes..."
psql "$CONN_STR" -f 05_indexes_explain.sql
if [ $? -eq 0 ]; then
    echo "✓ Indexes created"
else
    echo "✗ Index creation failed"
    exit 1
fi
echo ""

echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""

# Verify data
echo "Verifying data..."
echo ""
psql "$CONN_STR" -c "
SELECT 
    'Branches' as table_name, COUNT(*) as count FROM branch
UNION ALL
SELECT 'Customers', COUNT(*) FROM customer
UNION ALL
SELECT 'Accounts', COUNT(*) FROM account
UNION ALL
SELECT 'Transactions', COUNT(*) FROM bank_transaction;
"

echo ""
echo "You can now:"
echo "  1. Run queries: psql \"\$NEON_CONNECTION_STRING\" -f 03_queries.sql"
echo "  2. Use Python CLI: python cli_interaction_neon.py"
echo "  3. Connect interactively: psql \"\$NEON_CONNECTION_STRING\""
echo ""
