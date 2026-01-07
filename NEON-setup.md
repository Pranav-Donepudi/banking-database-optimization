# Neon Database Setup Guide

This guide shows how to use this project with Neon (cloud PostgreSQL).

## Quick Connection

Your Neon connection string:
```
postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require
```

## Option 1: Using psql with Connection String

### Run SQL Scripts Directly

```bash
# Run schema creation
psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -f 01_schema.sql

psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -f 02_inserts.sql

psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -f 03_queries.sql

psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -f 04_views.sql

psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -f 05_indexes_explain.sql
```

### Interactive psql Session

```bash
# Connect interactively
psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

# Then run scripts inside psql
\i 01_schema.sql
\i 02_inserts.sql
\i 03_queries.sql
\i 04_views.sql
\i 05_indexes_explain.sql
```

## Option 2: Using Environment Variables

### Set Connection String as Environment Variable

```bash
# Export connection string (replace <pw> with your actual password)
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

# Then use it with psql
psql "$NEON_CONNECTION_STRING" -f 01_schema.sql
psql "$NEON_CONNECTION_STRING" -f 02_inserts.sql
# ... etc
```

## Option 3: Use Python CLI with Connection String

The unified `cli_interaction.py` now supports both Neon and local PostgreSQL automatically!

### Method 1: Environment Variable (Recommended)

```bash
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

python3 cli_interaction.py
```

### Method 2: Individual Environment Variables

```bash
export DB_HOST='ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech'
export DB_NAME='neondb'
export DB_USER='neondb_owner'
export DB_PASSWORD='YOUR_ACTUAL_PASSWORD'
export DB_PORT='5432'
export DB_SSLMODE='require'

python3 cli_interaction.py
```

The CLI automatically detects and uses the connection string or individual variables!

## Quick Setup Script

Create a file `setup_neon.sh`:

```bash
#!/bin/bash

# Replace <pw> with your actual password
CONN_STR='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

echo "Setting up Neon database..."
psql "$CONN_STR" -f 01_schema.sql
psql "$CONN_STR" -f 02_inserts.sql
psql "$CONN_STR" -f 03_queries.sql
psql "$CONN_STR" -f 04_views.sql
psql "$CONN_STR" -f 05_indexes_explain.sql
echo "Setup complete!"
```

Make it executable and run:
```bash
chmod +x setup_neon.sh
./setup_neon.sh
```

## Verify Connection

Test your connection:

```bash
psql 'postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require' -c "SELECT version();"
```

## Important Notes

1. **SSL Required**: Neon requires SSL connections (`sslmode=require`)
2. **Password**: Replace `<pw>` with your actual Neon database password
3. **Pooler vs Direct**: Your connection string uses the pooler endpoint. For direct connection, remove `-pooler` from the hostname.
4. **Connection Limits**: Neon free tier has connection limits. The pooler helps manage this.

## Troubleshooting

### SSL Error
If you get SSL errors, ensure `sslmode=require` is in your connection string.

### Connection Timeout
- Check your internet connection
- Verify the connection string is correct
- Try the direct connection (without `-pooler`)

### Authentication Failed
- Double-check your password
- Ensure username is correct (`neondb_owner`)

## Next Steps

1. Run all SQL scripts in order (01-05)
2. Verify data was inserted:
   ```sql
   SELECT COUNT(*) FROM customer;
   SELECT COUNT(*) FROM account;
   SELECT COUNT(*) FROM bank_transaction;
   ```
3. Test the Python CLI with your Neon connection
4. Run queries and explore the data!
