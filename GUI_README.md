# GUI Interface Guide

## Overview

The GUI interface (`gui_interaction.py`) provides a modern, visual way to interact with the banking database. It's built with **tkinter**, which comes built-in with Python, so no additional dependencies are needed!

## Features

- 🎨 **Modern Design**: Clean, professional interface with color-coded sections
- 📊 **Table View**: Interactive tables for query results with scrolling
- 🔌 **Easy Connection**: Simple dialog to connect to your Neon database
- ⚡ **Quick Access**: One-click access to all main features
- 📈 **Query Visualization**: See execution plans in formatted text

## Installation

No additional installation needed! tkinter comes with Python.

Just make sure you have:
- Python 3.7+
- psycopg2-binary (for database connection)

## Usage

### 1. Set Connection String (Optional)

You can set it as an environment variable:
```bash
export NEON_CONNECTION_STRING='postgresql://neondb_owner:<pw>@ep-fragrant-butterfly-a4m62a80-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'
```

### 2. Run the GUI

```bash
python3 gui_interaction.py
```

### 3. Connect to Database

If not auto-connected, click **"🔌 Connect/Reconnect"** button and enter your connection string.

## Menu Options

### 👥 Customer Summary
- Shows top 50 customers by total balance
- Displays account count, transaction volume, and more
- Click to view in table format

### 🏢 Branch Transaction Volume
- Shows transaction statistics per branch
- Includes success rates, average amounts
- Sorted by total transaction volume

### 💳 Recent Transactions
- Enter an Account ID
- View last 20 successful transactions for that account
- Shows transaction details in table

### ⚡ Query Optimization
- Displays EXPLAIN ANALYZE output
- Shows execution plan with timing
- Helps understand query performance

## Screenshots Description

The GUI has:
- **Header**: Title bar with project name
- **Left Panel**: Menu buttons with icons
- **Right Panel**: Results display area
  - Table view for query results
  - Text view for EXPLAIN output
- **Status Bar**: Connection status at bottom

## Tips

1. **Connection**: The GUI tries to auto-connect using environment variables. If it fails, use the Connect button.

2. **Table Navigation**: Use scrollbars or mouse wheel to navigate large result sets.

3. **Account ID**: For recent transactions, you can find account IDs from the customer summary first.

4. **Query Plans**: The optimization view shows detailed execution plans - useful for understanding index usage.

## Troubleshooting

### "Module not found: tkinter"
- On Linux, install: `sudo apt-get install python3-tk`
- On macOS/Windows, tkinter should be included

### Connection Issues
- Check your connection string format
- Ensure SSL mode is set to 'require' for Neon
- Verify your password is correct

### No Data Showing
- Make sure you've run the SQL setup scripts first
- Check that views are created: `SELECT * FROM customer_summary_view LIMIT 1;`

## Comparison: GUI vs CLI

| Feature | GUI | CLI |
|---------|-----|-----|
| Visual Appeal | ✅ Modern, colorful | ✅ Text-based |
| Ease of Use | ✅ Point and click | ✅ Keyboard shortcuts |
| Dependencies | ✅ tkinter (built-in) | ✅ None (just Python) |
| Table Formatting | ✅ Automatic | ✅ With tabulate |
| Scripting | ❌ Manual | ✅ Can be automated |
| Resource Usage | ⚠️ Higher | ✅ Lower |

**Recommendation**: Use GUI for exploration and demos, CLI for automation and scripting.

## Future Enhancements (Ideas)

- Export results to CSV
- Save query history
- Custom query builder
- Charts and graphs
- Dark mode theme

---

**Note**: This GUI is an optional enhancement. The project requirements specify CLI-only, but the GUI provides a nice visual alternative for presentations and demos!
