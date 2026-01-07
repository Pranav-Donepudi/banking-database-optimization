# Retail Banking Transaction Analysis and Query Optimization System

**Advanced Databases Laboratory Mini Project**

A database-centric project demonstrating SQL fundamentals, query optimization, and database interaction through a retail banking transaction analysis system.

---

## 📋 Project Overview

This project implements a complete banking database system with:
- **Schema Design**: Normalized relational database (Customer, Account, Bank_Transaction, Branch)
- **SQL Demonstrations**: Joins, subqueries, aggregations, set operations
- **Query Optimization**: Index creation and EXPLAIN analysis
- **Reporting Views**: Reusable views for common queries
- **Terminal CLI**: Simple Python-based interaction layer

**Key Constraint**: No web frontend, no GUI - purely database-focused with terminal interaction.

---

## 🎯 Learning Objectives

- Design and implement normalized database schemas
- Write complex SQL queries (joins, subqueries, aggregations)
- Create and utilize database views
- Understand query execution plans and optimization
- Apply indexing strategies for performance
- Build simple database interaction layers

---

## 📁 Project Structure

```
Banking-Project/
├── PRD.md                      # Product Requirements Document
├── README.md                   # This file
├── requirements.txt            # Python dependencies
├── 01_schema.sql              # Database schema creation
├── 02_inserts.sql             # Sample data insertion
├── 03_queries.sql             # SQL query demonstrations
├── 04_views.sql               # Reporting views
├── 05_indexes_explain.sql     # Index creation and optimization
└── cli_interaction.py         # Python CLI interface
```

---

## 🚀 Quick Start

### Prerequisites

- **PostgreSQL 12+** (local installation or Neon cloud)
- **Python 3.7+**
- **psql** command-line client
- **pip** (Python package manager)

> **Using Neon Cloud?** See [NEON_SETUP.md](NEON_SETUP.md) for specific instructions.

### Installation

1. **Install PostgreSQL** (if not already installed):
   ```bash
   # macOS
   brew install postgresql@14
   brew services start postgresql@14
   
   # Linux (Ubuntu/Debian)
   sudo apt-get install postgresql postgresql-contrib
   sudo systemctl start postgresql
   ```

2. **Install Python Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

### Database Setup

1. **Create Database**:
   ```bash
   # Using psql
   psql -U postgres
   CREATE DATABASE banking_db;
   \q
   
   # Or using createdb
   createdb banking_db
   ```

2. **Run SQL Scripts** (in order):
   ```bash
   # Connect to database
   psql -U postgres -d banking_db
   
   # Execute scripts
   \i 01_schema.sql
   \i 02_inserts.sql
   \i 03_queries.sql
   \i 04_views.sql
   \i 05_indexes_explain.sql
   ```

   Or from command line:
   ```bash
   psql -U postgres -d banking_db -f 01_schema.sql
   psql -U postgres -d banking_db -f 02_inserts.sql
   psql -U postgres -d banking_db -f 03_queries.sql
   psql -U postgres -d banking_db -f 04_views.sql
   psql -U postgres -d banking_db -f 05_indexes_explain.sql
   ```

3. **Verify Setup**:
   ```sql
   -- Check tables
   \dt
   
   -- Check data
   SELECT COUNT(*) FROM customer;
   SELECT COUNT(*) FROM account;
   SELECT COUNT(*) FROM bank_transaction;
   ```

### Running the CLI

**For Neon Database:**
```bash
# Set connection string
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

# Run CLI (automatically detects Neon connection string)
python3 cli_interaction.py
```

**For Local PostgreSQL:**

1. **Configure Database Connection**:
   
   Edit `cli_interaction.py` and update `DB_CONFIG`:
   ```python
   DB_CONFIG = {
       'host': 'localhost',
       'database': 'banking_db',
       'user': 'postgres',
       'password': 'your_password',
       'port': '5432'
   }
   ```
   
   Or set environment variables:
   ```bash
   export DB_HOST=localhost
   export DB_NAME=banking_db
   export DB_USER=postgres
   export DB_PASSWORD=your_password
   ```

2. **Run CLI**:
   ```bash
   python cli_interaction.py
   ```

3. **Use the Menu**:
   - Option 1: View Customer Summary Report
   - Option 2: View Branch-wise Transaction Volume
   - Option 3: Show Recent Transactions for Account
   - Option 4: Run Query Optimization Demo
   - Option 5: Exit

---

## 📚 Script Descriptions

### 01_schema.sql
Creates the database schema:
- **Sequences**: Auto-incrementing primary keys
- **Tables**: Branch, Customer, Account, Bank_Transaction
- **Constraints**: Primary keys, foreign keys, check constraints
- **Comments**: Table and column documentation

### 02_inserts.sql
Inserts sample data:
- 8 branches across different cities
- 80 customers with realistic information
- 150 accounts (various types and statuses)
- 800+ transactions (deposits, withdrawals, transfers, interest)

### 03_queries.sql
Demonstrates SQL concepts:
- **Inner Joins**: Multiple table joins
- **Left Outer Joins**: Finding missing relationships
- **Subqueries**: EXISTS, IN, FROM clause, correlated subqueries
- **Aggregations**: COUNT, SUM, AVG, GROUP BY, HAVING
- **Set Operations**: UNION, INTERSECT, EXCEPT

### 04_views.sql
Creates reporting views:
- `customer_summary_view`: Customer-level statistics
- `branch_transaction_summary_view`: Branch-level statistics
- `account_transaction_summary_view`: Account-level statistics (bonus)
- `monthly_transaction_summary_view`: Monthly trends (bonus)

### 05_indexes_explain.sql
Demonstrates query optimization:
- **Baseline EXPLAIN**: Query plans without indexes
- **Index Creation**: Foreign keys, composite indexes, partial indexes
- **Post-Index EXPLAIN**: Query plans with indexes
- **Performance Comparison**: Seq Scan vs Index Scan

### cli_interaction.py
Terminal-based interaction layer:
- Menu-driven interface
- Database connectivity using psycopg2
- Query execution and result display
- No ORM, no web framework

---

## 🔍 Key SQL Concepts Demonstrated

### Joins
- **Inner Join**: Matching records from multiple tables
- **Left Outer Join**: All records from left table, matching from right

### Subqueries
- **EXISTS**: Check for existence of related records
- **IN**: Filter by list of values
- **FROM Clause**: Derived tables for complex aggregations
- **Correlated**: Subqueries referencing outer query

### Aggregations
- **GROUP BY**: Grouping rows for aggregation
- **HAVING**: Filtering groups after aggregation
- **Functions**: COUNT, SUM, AVG, MIN, MAX

### Set Operations
- **UNION**: Combine results from multiple queries
- **INTERSECT**: Find common records
- **EXCEPT**: Find records in first but not second query

---

## 🎓 Query Optimization

### Indexes Created
1. `idx_account_customer_id`: Foreign key index
2. `idx_account_branch_id`: Foreign key index
3. `idx_transaction_account_id`: Foreign key index
4. `idx_transaction_date`: Date range queries
5. `idx_transaction_account_date`: Composite index (account_id, transaction_date)
6. `idx_account_status`: Partial index (Active accounts only)
7. `idx_transaction_status`: Partial index (Success transactions only)
8. `idx_account_type`: Account type filtering/grouping

### Performance Analysis
Use `EXPLAIN (ANALYZE, BUFFERS)` to:
- Compare Seq Scan vs Index Scan
- Measure execution time improvements
- Analyze buffer I/O operations
- Understand query planner decisions

---

## 🧪 Testing Queries

### Sample Queries to Try

```sql
-- Customer summary
SELECT * FROM customer_summary_view 
ORDER BY total_balance DESC LIMIT 10;

-- Branch performance
SELECT * FROM branch_transaction_summary_view 
ORDER BY total_volume DESC;

-- Recent transactions for account
SELECT * FROM bank_transaction 
WHERE account_id = 10 
  AND status = 'Success'
ORDER BY transaction_date DESC 
LIMIT 10;

-- Query optimization demo
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, c.first_name, a.balance
FROM account a
INNER JOIN customer c ON a.customer_id = c.customer_id
WHERE a.status = 'Active'
ORDER BY a.balance DESC
LIMIT 20;
```

---

## 🐛 Troubleshooting

### Connection Issues
- **Error**: "could not connect to server"
  - **Solution**: Ensure PostgreSQL is running (`pg_isready`)
  - Check connection parameters in `cli_interaction.py`

### Permission Issues
- **Error**: "permission denied"
  - **Solution**: Grant privileges: `GRANT ALL ON DATABASE banking_db TO your_user;`

### Module Not Found
- **Error**: "No module named 'psycopg2'"
  - **Solution**: Install dependencies: `pip install -r requirements.txt`

### Script Execution Errors
- **Error**: SQL syntax errors
  - **Solution**: Check PostgreSQL version (12+ required)
  - Verify script file paths

---

## 📖 Database Algorithm: External Sort-Merge

### Overview
External Sort-Merge is used when sorting data exceeds available memory (`work_mem` in PostgreSQL).

### When Triggered
- `ORDER BY` clauses on large datasets
- `GROUP BY` operations requiring sorting
- `DISTINCT` operations
- Merge joins requiring sorted input

### Process
1. **Sort Phase**: Create sorted runs (chunks) that fit in memory
2. **Merge Phase**: Merge runs using priority queue/heap
3. **Multi-pass**: If runs exceed merge fan-in, perform multiple merge passes

### Relation to Project
- Visible in `EXPLAIN` output as "External Merge Sort"
- Can be avoided by creating indexes on sort columns
- Performance improves with larger `work_mem` setting

See PRD.md Section 8 for detailed explanation and pseudocode.

---

## 📝 Viva Preparation

### Key Topics to Explain

1. **Schema Design**
   - Why normalization (3NF)?
   - Why sequences for primary keys?
   - Relationship types (1:M, M:1)

2. **SQL Queries**
   - When to use INNER vs LEFT OUTER JOIN?
   - EXISTS vs IN subqueries?
   - WHERE vs HAVING?

3. **Optimization**
   - How indexes improve performance?
   - Why composite indexes?
   - Seq Scan vs Index Scan?

4. **Views**
   - Why use views?
   - Views vs materialized views?

5. **Algorithm**
   - External Sort-Merge process
   - When it's triggered
   - How to optimize

See PRD.md Section 10 for detailed viva preparation notes.

---

## 🔧 Configuration

### PostgreSQL Settings
For better optimization demonstrations, consider:
```sql
-- Increase work_mem for sorting
SET work_mem = '64MB';

-- Enable query timing
\timing

-- Show query plans
EXPLAIN (ANALYZE, BUFFERS, VERBOSE);
```

### Python CLI Configuration
Edit `cli_interaction.py`:
- Database connection parameters
- Result display limits
- Table formatting options

---

## 📄 License

This is an academic project for Advanced Databases Laboratory.

---

## 👥 Author

Advanced Databases Lab Project  
**Target Audience**: 3rd/4th year Advanced Databases Lab students

---

## 📚 References

- PostgreSQL Documentation: https://www.postgresql.org/docs/
- SQL Tutorial: https://www.postgresqltutorial.com/
- Database System Concepts (Silberschatz, Korth, Sudarshan)

---

## 🖥️ Optional GUI Interface

An optional GUI interface is available for a more visual experience:

```bash
python3 gui_interaction.py
```

**Features:**
- Modern, clean interface built with tkinter (no extra dependencies)
- Interactive menu buttons
- Table view for query results
- Connection dialog for easy setup
- Query optimization visualization

**Note:** The GUI is an optional enhancement. The CLI (`cli_interaction.py` or `cli_interaction_neon.py`) remains the primary interface as per project requirements.

---

## ✅ Project Checklist

- [x] Schema design with sequences and constraints
- [x] Sample data insertion
- [x] SQL query demonstrations (joins, subqueries, aggregations, sets)
- [x] Reporting views creation
- [x] Index creation and optimization
- [x] Python CLI interaction layer
- [x] Optional GUI interface (enhancement)
- [x] Comprehensive documentation (PRD, README)
- [x] Algorithm explanation (External Sort-Merge)

---

**For detailed requirements and specifications, see PRD.md**

requirements.txt
# Python Dependencies for Retail Banking Transaction Analysis System
# Terminal-based CLI Interface

# Database connectivity
psycopg2-binary>=2.9.0

# Table formatting (optional but recommended)
tabulate>=0.9.0

# Note: psycopg2-binary is recommended for easier installation
# If you need to build from source, use psycopg2 instead (requires PostgreSQL dev libraries)

