# Quick Start Commands

## For Neon Database

### 1. Set Connection String
```bash
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<YOUR_PASSWORD>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'
```
(Replace `<YOUR_PASSWORD>` with your actual password)

### 2. Check Dependencies
```bash
./check_dependencies.sh
```

### 3. Install Python Dependencies (if missing)
```bash
pip3 install -r requirements.txt
# or
pip3 install --user psycopg2-binary tabulate
```

### 4. Run Setup Script
```bash
./setup_neon.sh
```

### 5. Run Python CLI
```bash
python3 cli_interaction.py
```

## Common Commands

### Check if everything is ready:
```bash
./check_dependencies.sh
```

### Run SQL scripts manually:
```bash
# Set connection string first
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

# Run scripts
psql "$NEON_CONNECTION_STRING" -f 01_schema.sql
psql "$NEON_CONNECTION_STRING" -f 02_inserts.sql
psql "$NEON_CONNECTION_STRING" -f 04_views.sql
psql "$NEON_CONNECTION_STRING" -f 05_indexes_explain.sql
```

### Connect to database interactively:
```bash
psql "$NEON_CONNECTION_STRING"
```

## Important Notes

- **Use `python3` not `python`** on macOS
- **Filename is `cli_interaction_neon.py`** (not `cli_neon.py`)
- **Set connection string** before running setup or CLI
- **Replace `<YOUR_PASSWORD>`** with your actual Neon password
