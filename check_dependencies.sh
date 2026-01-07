#!/bin/bash

# Dependency Check Script for Neon Database Setup
# This script checks if all required tools and dependencies are installed

echo "=========================================="
echo "Dependency Check"
echo "=========================================="
echo ""

# Check for psql
echo "1. Checking for psql (PostgreSQL client)..."
if command -v psql &> /dev/null; then
    PSQL_VERSION=$(psql --version)
    echo "   ✓ psql found: $PSQL_VERSION"
else
    echo "   ✗ psql not found!"
    echo "   Install PostgreSQL client:"
    echo "     macOS: brew install postgresql"
    echo "     Linux: sudo apt-get install postgresql-client"
    exit 1
fi
echo ""

# Check for Python
echo "2. Checking for Python..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo "   ✓ Python found: $PYTHON_VERSION"
    PYTHON_CMD="python3"
elif command -v python &> /dev/null; then
    PYTHON_VERSION=$(python --version)
    echo "   ✓ Python found: $PYTHON_VERSION"
    PYTHON_CMD="python"
else
    echo "   ✗ Python not found!"
    echo "   Install Python 3.7+ from https://www.python.org/"
    exit 1
fi
echo ""

# Check Python version
echo "3. Checking Python version..."
PYTHON_VER=$($PYTHON_CMD -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
PYTHON_MAJOR=$(echo $PYTHON_VER | cut -d. -f1)
PYTHON_MINOR=$(echo $PYTHON_VER | cut -d. -f2)

if [ "$PYTHON_MAJOR" -ge 3 ] && [ "$PYTHON_MINOR" -ge 7 ]; then
    echo "   ✓ Python version $PYTHON_VER is compatible (requires 3.7+)"
else
    echo "   ✗ Python version $PYTHON_VER is too old (requires 3.7+)"
    exit 1
fi
echo ""

# Check for pip
echo "4. Checking for pip..."
if command -v pip3 &> /dev/null; then
    echo "   ✓ pip3 found"
    PIP_CMD="pip3"
elif command -v pip &> /dev/null; then
    echo "   ✓ pip found"
    PIP_CMD="pip"
else
    echo "   ✗ pip not found!"
    echo "   Install pip: $PYTHON_CMD -m ensurepip --upgrade"
    exit 1
fi
echo ""

# Check Python dependencies
echo "5. Checking Python dependencies..."
echo ""

# Check psycopg2
if $PYTHON_CMD -c "import psycopg2" 2>/dev/null; then
    PSYCOPG2_VERSION=$($PYTHON_CMD -c "import psycopg2; print(psycopg2.__version__)" 2>/dev/null || echo "installed")
    echo "   ✓ psycopg2 found (version: $PSYCOPG2_VERSION)"
else
    echo "   ✗ psycopg2 not found"
    echo "   Install with: $PIP_CMD install psycopg2-binary"
    MISSING_DEPS=1
fi

# Check tabulate
if $PYTHON_CMD -c "import tabulate" 2>/dev/null; then
    TABULATE_VERSION=$($PYTHON_CMD -c "import tabulate; print(tabulate.__version__)" 2>/dev/null || echo "installed")
    echo "   ✓ tabulate found (version: $TABULATE_VERSION)"
else
    echo "   ⚠ tabulate not found (optional but recommended)"
    echo "   Install with: $PIP_CMD install tabulate"
    echo "   (CLI will work without it, but table formatting will be simpler)"
fi
echo ""

# Check if SQL files exist
echo "6. Checking SQL script files..."
SQL_FILES=("01_schema.sql" "02_inserts.sql" "03_queries.sql" "04_views.sql" "05_indexes_explain.sql")
ALL_FILES_EXIST=1

for file in "${SQL_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "   ✓ $file found"
    else
        echo "   ✗ $file not found!"
        ALL_FILES_EXIST=0
    fi
done
echo ""

# Check if Python CLI files exist
echo "7. Checking Python CLI files..."
if [ -f "cli_interaction.py" ]; then
    echo "   ✓ cli_interaction.py found"
else
    echo "   ⚠ cli_interaction.py not found (optional)"
fi

if [ -f "cli_interaction_neon.py" ]; then
    echo "   ✓ cli_interaction_neon.py found"
else
    echo "   ⚠ cli_interaction_neon.py not found (optional)"
fi
echo ""

# Check for connection string
echo "8. Checking Neon connection string..."
if [ -z "$NEON_CONNECTION_STRING" ]; then
    echo "   ⚠ NEON_CONNECTION_STRING not set"
    echo "   Set it with:"
    echo "     export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'"
    echo "   (Replace <pw> with your actual password)"
else
    echo "   ✓ NEON_CONNECTION_STRING is set"
    # Test connection (optional, might take a moment)
    echo "   Testing connection..."
    if psql "$NEON_CONNECTION_STRING" -c "SELECT 1;" > /dev/null 2>&1; then
        echo "   ✓ Connection test successful!"
    else
        echo "   ⚠ Connection test failed (check your password and connection string)"
    fi
fi
echo ""

# Summary
echo "=========================================="
echo "Summary"
echo "=========================================="

if [ -z "$MISSING_DEPS" ] && [ "$ALL_FILES_EXIST" -eq 1 ]; then
    echo "✓ All required dependencies are installed!"
    echo ""
    echo "Next steps:"
    echo "  1. Set your Neon connection string:"
    echo "     export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'"
    echo ""
    echo "  2. Run the setup script:"
    echo "     ./setup_neon.sh"
    echo ""
    exit 0
else
    echo "⚠ Some dependencies are missing or files not found."
    echo ""
    if [ -n "$MISSING_DEPS" ]; then
        echo "Install missing Python dependencies:"
        echo "  $PIP_CMD install -r requirements.txt"
        echo ""
    fi
    exit 1
fi
