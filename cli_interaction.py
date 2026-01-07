#!/usr/bin/env python3
"""
Retail Banking Transaction Analysis System
Terminal-based CLI Interaction Layer

This is a simple menu-driven command-line interface for interacting with
the banking database. It demonstrates database connectivity from applications
without using ORMs or web frameworks.

Requirements:
- Python 3.7+
- psycopg2 library
- tabulate library (for pretty table formatting)
- PostgreSQL database with banking schema loaded

Author: Advanced Databases Lab Project
"""

import psycopg2
import os
from urllib.parse import urlparse, parse_qs
from datetime import datetime
from typing import Optional, List, Tuple

# Try to import tabulate, fall back to simple formatting if not available
try:
    from tabulate import tabulate
    HAS_TABULATE = True
except ImportError:
    HAS_TABULATE = False
    print("Warning: tabulate not installed. Using simple table formatting.")
    print("Install with: pip install tabulate")

# ====================================================
# DATABASE CONFIGURATION
# ====================================================
# Supports both Neon connection strings and local PostgreSQL
# Priority: NEON_CONNECTION_STRING > Individual env vars > Default config

def parse_connection_string(conn_str: str) -> dict:
    """
    Parse a PostgreSQL connection string into psycopg2 parameters.
    Supports both full connection strings and individual parameters.
    
    Args:
        conn_str: PostgreSQL connection string (e.g., postgresql://user:pass@host/db)
        
    Returns:
        Dictionary of connection parameters
    """
    parsed = urlparse(conn_str)
    config = {
        'host': parsed.hostname,
        'database': parsed.path.lstrip('/'),
        'user': parsed.username,
        'password': parsed.password,
        'port': parsed.port or '5432'
    }
    
    # Parse query parameters (like sslmode)
    query_params = parse_qs(parsed.query)
    if 'sslmode' in query_params:
        config['sslmode'] = query_params['sslmode'][0]
    
    return config

def get_db_config():
    """
    Get database configuration with priority:
    1. NEON_CONNECTION_STRING environment variable (for Neon)
    2. Individual DB_* environment variables (for local or Neon)
    3. Default local PostgreSQL config
    """
    # Priority 1: Neon connection string
    neon_conn_str = os.getenv('NEON_CONNECTION_STRING')
    if neon_conn_str:
        print("Using NEON_CONNECTION_STRING environment variable")
        return parse_connection_string(neon_conn_str)
    
    # Priority 2: Individual environment variables
    if all(os.getenv(k) for k in ['DB_HOST', 'DB_NAME', 'DB_USER', 'DB_PASSWORD']):
        config = {
            'host': os.getenv('DB_HOST'),
            'database': os.getenv('DB_NAME'),
            'user': os.getenv('DB_USER'),
            'password': os.getenv('DB_PASSWORD'),
            'port': os.getenv('DB_PORT', '5432')
        }
        # Add sslmode if specified (for Neon)
        if os.getenv('DB_SSLMODE'):
            config['sslmode'] = os.getenv('DB_SSLMODE')
        return config
    
    # Priority 3: Default local PostgreSQL config
    return {
        'host': os.getenv('DB_HOST', 'localhost'),
        'database': os.getenv('DB_NAME', 'banking_db'),
        'user': os.getenv('DB_USER', 'postgres'),
        'password': os.getenv('DB_PASSWORD', ''),
        'port': os.getenv('DB_PORT', '5432')
    }

# ====================================================
# DATABASE CONNECTION
# ====================================================

def connect_db():
    """
    Establish connection to PostgreSQL database.
    Supports both Neon cloud and local PostgreSQL.
    
    Returns:
        psycopg2.connection: Database connection object
    """
    try:
        config = get_db_config()
        print(f"\nConnecting to {config['host']}...")
        conn = psycopg2.connect(**config)
        print("Connected successfully!")
        return conn
    except psycopg2.Error as e:
        print(f"Error connecting to database: {e}")
        print("\nConnection options:")
        print("1. Set NEON_CONNECTION_STRING environment variable (for Neon)")
        print("2. Set DB_HOST, DB_NAME, DB_USER, DB_PASSWORD (for local or Neon)")
        print("3. Edit cli_interaction.py to set default values")
        return None

# ====================================================
# UTILITY FUNCTIONS
# ====================================================

def print_table(headers: List[str], rows: List[Tuple], title: str = ""):
    """
    Print data in tabular format.
    
    Args:
        headers: List of column headers
        rows: List of tuples representing rows
        title: Optional title for the table
    """
    if title:
        print(f"\n{title}")
        print("=" * len(title))
    
    if HAS_TABULATE:
        print(tabulate(rows, headers=headers, tablefmt='grid', floatfmt='.2f'))
    else:
        # Simple formatting without tabulate
        col_widths = [len(str(h)) for h in headers]
        for row in rows:
            for i, cell in enumerate(row):
                col_widths[i] = max(col_widths[i], len(str(cell)))
        
        # Print header
        header_row = " | ".join(str(h).ljust(col_widths[i]) for i, h in enumerate(headers))
        print(header_row)
        print("-" * len(header_row))
        
        # Print rows
        for row in rows:
            row_str = " | ".join(str(cell).ljust(col_widths[i]) for i, cell in enumerate(row))
            print(row_str)
    
    print(f"\nTotal rows: {len(rows)}")

def execute_query(conn, query: str, params: Optional[Tuple] = None) -> Optional[List[Tuple]]:
    """
    Execute a SELECT query and return results.
    
    Args:
        conn: Database connection
        query: SQL query string
        params: Optional parameters for parameterized query
    
    Returns:
        List of tuples (rows) or None on error
    """
    try:
        cur = conn.cursor()
        if params:
            cur.execute(query, params)
        else:
            cur.execute(query)
        rows = cur.fetchall()
        cur.close()
        return rows
    except psycopg2.Error as e:
        print(f"Database error: {e}")
        return None

def get_column_names(conn, query: str) -> List[str]:
    """
    Get column names from a query.
    
    Args:
        conn: Database connection
        query: SQL query string
    
    Returns:
        List of column names
    """
    try:
        cur = conn.cursor()
        cur.execute(query)
        return [desc[0] for desc in cur.description]
    except psycopg2.Error:
        return []
    finally:
        if 'cur' in locals():
            cur.close()

# ====================================================
# MENU OPTION FUNCTIONS
# ====================================================

def option_1_customer_summary(conn):
    """
    Menu Option 1: View Customer Summary Report
    Uses the customer_summary_view to display customer statistics.
    """
    print("\n" + "=" * 60)
    print("Customer Summary Report")
    print("=" * 60)
    
    query = """
        SELECT 
            customer_id,
            customer_name,
            email,
            total_accounts,
            total_balance,
            total_transactions,
            successful_transactions,
            total_transaction_volume
        FROM customer_summary_view
        ORDER BY total_balance DESC
        LIMIT 25;
    """
    
    headers = get_column_names(conn, query)
    rows = execute_query(conn, query)
    
    if rows:
        print_table(headers, rows, "Top 25 Customers by Total Balance")
    else:
        print("No data found or error occurred.")

def option_2_branch_summary(conn):
    """
    Menu Option 2: View Branch-wise Transaction Volume
    Uses the branch_transaction_summary_view to display branch statistics.
    """
    print("\n" + "=" * 60)
    print("Branch-wise Transaction Volume")
    print("=" * 60)
    
    query = """
        SELECT 
            branch_name,
            branch_city,
            total_accounts,
            unique_customers,
            total_transactions,
            successful_transactions,
            total_volume,
            avg_transaction_amount,
            success_rate_percent
        FROM branch_transaction_summary_view
        ORDER BY total_volume DESC;
    """
    
    headers = get_column_names(conn, query)
    rows = execute_query(conn, query)
    
    if rows:
        print_table(headers, rows, "Branch Transaction Summary")
    else:
        print("No data found or error occurred.")

def option_3_recent_transactions(conn):
    """
    Menu Option 3: Show Recent Successful Transactions for an Account
    Prompts user for account_id and displays recent transactions.
    """
    print("\n" + "=" * 60)
    print("Recent Transactions for Account")
    print("=" * 60)
    
    try:
        account_id = input("Enter Account ID: ").strip()
        
        if not account_id.isdigit():
            print("Error: Account ID must be a number.")
            return
        
        account_id = int(account_id)
        
        # First, verify account exists
        verify_query = "SELECT account_id, account_type, balance FROM account WHERE account_id = %s"
        account_info = execute_query(conn, verify_query, (account_id,))
        
        if not account_info:
            print(f"Error: Account ID {account_id} not found.")
            return
        
        print(f"\nAccount Information:")
        print(f"  Account ID: {account_info[0][0]}")
        print(f"  Account Type: {account_info[0][1]}")
        print(f"  Current Balance: ${account_info[0][2]:,.2f}")
        
        # Get recent transactions
        query = """
            SELECT 
                transaction_id,
                transaction_type,
                amount,
                transaction_date,
                status,
                description
            FROM bank_transaction
            WHERE account_id = %s
              AND status = 'Success'
            ORDER BY transaction_date DESC
            LIMIT 15;
        """
        
        headers = get_column_names(conn, query)
        rows = execute_query(conn, query, (account_id,))
        
        if rows:
            print_table(headers, rows, f"Recent Transactions for Account {account_id}")
        else:
            print(f"No successful transactions found for Account ID {account_id}.")
            
    except ValueError:
        print("Error: Invalid input. Please enter a valid Account ID.")
    except KeyboardInterrupt:
        print("\nOperation cancelled.")
    except Exception as e:
        print(f"Error: {e}")

def option_4_optimization_demo(conn):
    """
    Menu Option 4: Run EXPLAIN ANALYZE Optimization Demo
    Shows query execution plans before and after indexing.
    """
    print("\n" + "=" * 60)
    print("Query Optimization Demo")
    print("=" * 60)
    print("\nThis demo shows the difference between Seq Scan and Index Scan.")
    print("Note: For best results, ensure indexes are created (05_indexes_explain.sql)")
    print("\n" + "-" * 60)
    
    # Query to demonstrate: Join account with customer
    query = """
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
    """
    
    explain_query = f"EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT) {query}"
    
    try:
        cur = conn.cursor()
        cur.execute(explain_query)
        plan = cur.fetchall()
        cur.close()
        
        print("\nQuery Execution Plan:")
        print("=" * 60)
        for row in plan:
            print(row[0])
        print("=" * 60)
        
        print("\nKey Observations:")
        print("- Look for 'Seq Scan' (sequential scan) vs 'Index Scan'")
        print("- Check 'Execution Time' to see query performance")
        print("- 'Buffers: shared hit/read' shows I/O operations")
        print("- Lower execution time and fewer buffers = better performance")
        
    except psycopg2.Error as e:
        print(f"Error executing EXPLAIN: {e}")

def display_menu():
    """Display the main menu."""
    print("\n" + "=" * 60)
    print("Retail Banking Transaction Analysis System")
    print("=" * 60)
    print("1. View Customer Summary Report")
    print("2. View Branch-wise Transaction Volume")
    print("3. Show Recent Transactions for Account")
    print("4. Run Query Optimization Demo")
    print("5. Exit")
    print("=" * 60)

# ====================================================
# MAIN PROGRAM
# ====================================================

def main():
    """
    Main program loop.
    """
    print("\n" + "=" * 60)
    print("Retail Banking Transaction Analysis System")
    print("Terminal-based CLI Interface")
    print("=" * 60)
    print("\nConnecting to database...")
    
    # Connect to database
    conn = connect_db()
    if not conn:
        print("\nFailed to connect to database. Exiting.")
        return
    
    print("Connected successfully!\n")
    
    # Main menu loop
    while True:
        try:
            display_menu()
            choice = input("\nEnter your choice (1-5): ").strip()
            
            if choice == '1':
                option_1_customer_summary(conn)
            elif choice == '2':
                option_2_branch_summary(conn)
            elif choice == '3':
                option_3_recent_transactions(conn)
            elif choice == '4':
                option_4_optimization_demo(conn)
            elif choice == '5':
                print("\nThank you for using the Banking Transaction Analysis System!")
                print("Goodbye!")
                break
            else:
                print("\nInvalid choice. Please enter a number between 1 and 5.")
            
            # Pause before showing menu again
            if choice != '5':
                input("\nPress Enter to continue...")
                
        except KeyboardInterrupt:
            print("\n\nOperation cancelled. Exiting...")
            break
        except Exception as e:
            print(f"\nUnexpected error: {e}")
            input("Press Enter to continue...")
    
    # Close database connection
    if conn:
        conn.close()
        print("\nDatabase connection closed.")

if __name__ == "__main__":
    main()
