#!/usr/bin/env python3
"""
Retail Banking Transaction Analysis System
GUI Interface (Optional Enhancement)

A simple, modern GUI built with tkinter for database interaction.
This is an optional enhancement - the CLI remains the primary interface.

Requirements:
- Python 3.7+
- psycopg2 library
- tkinter (usually comes with Python)

Usage:
    python3 gui_interaction.py
"""

import tkinter as tk
from tkinter import ttk, messagebox, scrolledtext
import psycopg2
import os
from urllib.parse import urlparse, parse_qs
from typing import Optional, List, Tuple

# Try to import tabulate for better formatting
try:
    from tabulate import tabulate
    HAS_TABULATE = True
except ImportError:
    HAS_TABULATE = False

# ====================================================
# DATABASE CONFIGURATION
# ====================================================

def parse_neon_connection_string(conn_str: str) -> dict:
    """Parse Neon connection string into psycopg2 parameters."""
    parsed = urlparse(conn_str)
    config = {
        'host': parsed.hostname,
        'database': parsed.path.lstrip('/'),
        'user': parsed.username,
        'password': parsed.password,
        'port': parsed.port or '5432'
    }
    query_params = parse_qs(parsed.query)
    if 'sslmode' in query_params:
        config['sslmode'] = query_params['sslmode'][0]
    return config

def get_db_config():
    """Get database configuration."""
    neon_conn_str = os.getenv('NEON_CONNECTION_STRING')
    if neon_conn_str:
        return parse_neon_connection_string(neon_conn_str)
    
    # Try individual environment variables
    if all(os.getenv(k) for k in ['DB_HOST', 'DB_NAME', 'DB_USER', 'DB_PASSWORD']):
        return {
            'host': os.getenv('DB_HOST'),
            'database': os.getenv('DB_NAME'),
            'user': os.getenv('DB_USER'),
            'password': os.getenv('DB_PASSWORD'),
            'port': os.getenv('DB_PORT', '5432'),
            'sslmode': os.getenv('DB_SSLMODE', 'require')
        }
    
    return None

# ====================================================
# DATABASE CONNECTION
# ====================================================

class DatabaseConnection:
    """Manages database connection."""
    
    def __init__(self):
        self.conn = None
        self.config = None
    
    def connect(self, config=None):
        """Connect to database."""
        if config:
            self.config = config
        else:
            self.config = get_db_config()
        
        if not self.config:
            return False, "No database configuration found. Set NEON_CONNECTION_STRING environment variable."
        
        try:
            self.conn = psycopg2.connect(**self.config)
            return True, "Connected successfully!"
        except psycopg2.Error as e:
            return False, f"Connection error: {e}"
    
    def disconnect(self):
        """Disconnect from database."""
        if self.conn:
            self.conn.close()
            self.conn = None
    
    def execute_query(self, query: str, params: Optional[Tuple] = None) -> Tuple[bool, Optional[List[Tuple]], Optional[str]]:
        """Execute a SELECT query."""
        if not self.conn:
            return False, None, "Not connected to database"
        
        try:
            cur = self.conn.cursor()
            if params:
                cur.execute(query, params)
            else:
                cur.execute(query)
            rows = cur.fetchall()
            columns = [desc[0] for desc in cur.description] if cur.description else []
            cur.close()
            return True, rows, columns
        except psycopg2.Error as e:
            return False, None, str(e)

# ====================================================
# GUI APPLICATION
# ====================================================

class BankingGUI:
    """Main GUI application."""
    
    def __init__(self, root):
        self.root = root
        self.root.title("Retail Banking Transaction Analysis System")
        self.root.geometry("1200x800")
        self.root.configure(bg='#f0f0f0')
        
        # Database connection
        self.db = DatabaseConnection()
        
        # Setup UI
        self.setup_ui()
        
        # Try to connect automatically
        self.auto_connect()
    
    def setup_ui(self):
        """Setup the user interface."""
        # Header
        header_frame = tk.Frame(self.root, bg='#2c3e50', height=80)
        header_frame.pack(fill=tk.X, padx=0, pady=0)
        header_frame.pack_propagate(False)
        
        title_label = tk.Label(
            header_frame,
            text="🏦 Retail Banking Transaction Analysis",
            font=('Arial', 20, 'bold'),
            fg='white',
            bg='#2c3e50'
        )
        title_label.pack(pady=20)
        
        # Status bar
        status_frame = tk.Frame(self.root, bg='#34495e', height=30)
        status_frame.pack(fill=tk.X, side=tk.BOTTOM)
        
        self.status_label = tk.Label(
            status_frame,
            text="Not connected",
            font=('Arial', 10),
            fg='white',
            bg='#34495e',
            anchor='w'
        )
        self.status_label.pack(side=tk.LEFT, padx=10, pady=5)
        
        # Main content area
        main_frame = tk.Frame(self.root, bg='#f0f0f0')
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Left panel - Menu buttons
        left_panel = tk.Frame(main_frame, bg='#ecf0f1', width=250)
        left_panel.pack(side=tk.LEFT, fill=tk.Y, padx=(0, 10))
        left_panel.pack_propagate(False)
        
        menu_label = tk.Label(
            left_panel,
            text="Menu",
            font=('Arial', 14, 'bold'),
            bg='#ecf0f1',
            pady=10
        )
        menu_label.pack()
        
        # Menu buttons - All with black text on white background
        button_style = {
            'font': ('Arial', 11),
            'bg': 'white',
            'fg': 'black',
            'activebackground': '#ecf0f1',
            'activeforeground': 'black',
            'relief': tk.FLAT,
            'cursor': 'hand2',
            'pady': 12,
            'padx': 20
        }
        
        self.btn_customer = tk.Button(
            left_panel,
            text="👥 Customer Summary",
            command=self.show_customer_summary,
            **button_style
        )
        self.btn_customer.pack(fill=tk.X, padx=10, pady=5)
        
        self.btn_branch = tk.Button(
            left_panel,
            text="🏢 Branch Transaction Volume",
            command=self.show_branch_summary,
            **button_style
        )
        self.btn_branch.pack(fill=tk.X, padx=10, pady=5)
        
        self.btn_transactions = tk.Button(
            left_panel,
            text="💳 Recent Transactions",
            command=self.show_recent_transactions,
            **button_style
        )
        self.btn_transactions.pack(fill=tk.X, padx=10, pady=5)
        
        self.btn_optimization = tk.Button(
            left_panel,
            text="⚡ Query Optimization",
            command=self.show_optimization,
            **button_style
        )
        self.btn_optimization.pack(fill=tk.X, padx=10, pady=5)
        
        # Separator
        separator = tk.Frame(left_panel, bg='#bdc3c7', height=1)
        separator.pack(fill=tk.X, padx=10, pady=10)
        
        self.btn_new_customer = tk.Button(
            left_panel,
            text="➕ Add New Customer",
            command=self.show_add_customer,
            **button_style
        )
        self.btn_new_customer.pack(fill=tk.X, padx=10, pady=5)
        
        self.btn_db_structure = tk.Button(
            left_panel,
            text="🗄️ Database Structure",
            command=self.show_db_structure_menu,
            **button_style
        )
        self.btn_db_structure.pack(fill=tk.X, padx=10, pady=5)
        
        self.btn_connect = tk.Button(
            left_panel,
            text="🔌 Connect/Reconnect",
            command=self.connection_dialog,
            **button_style
        )
        self.btn_connect.pack(fill=tk.X, padx=10, pady=5)
        
        # Right panel - Results display
        right_panel = tk.Frame(main_frame, bg='white')
        right_panel.pack(side=tk.RIGHT, fill=tk.BOTH, expand=True)
        
        # Results title
        self.results_title = tk.Label(
            right_panel,
            text="Welcome! Select a menu option to begin.",
            font=('Arial', 14, 'bold'),
            bg='white',
            pady=10
        )
        self.results_title.pack()
        
        # Results display - Treeview for tables
        tree_frame = tk.Frame(right_panel, bg='white')
        tree_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Scrollbars
        v_scrollbar = ttk.Scrollbar(tree_frame, orient=tk.VERTICAL)
        v_scrollbar.pack(side=tk.RIGHT, fill=tk.Y)
        
        h_scrollbar = ttk.Scrollbar(tree_frame, orient=tk.HORIZONTAL)
        h_scrollbar.pack(side=tk.BOTTOM, fill=tk.X)
        
        # Treeview for results
        self.tree = ttk.Treeview(
            tree_frame,
            yscrollcommand=v_scrollbar.set,
            xscrollcommand=h_scrollbar.set,
            show='headings'
        )
        self.tree.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        
        v_scrollbar.config(command=self.tree.yview)
        h_scrollbar.config(command=self.tree.xview)
        
        # Text area for EXPLAIN results
        self.explain_text = scrolledtext.ScrolledText(
            right_panel,
            wrap=tk.WORD,
            font=('Courier', 10),
            bg='#2c3e50',
            fg='#ecf0f1',
            height=20
        )
        self.explain_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        self.explain_text.pack_forget()  # Hide initially
    
    def auto_connect(self):
        """Try to connect automatically."""
        success, message = self.db.connect()
        if success:
            self.update_status("Connected", "green")
        else:
            self.update_status("Not connected - Click Connect/Reconnect", "red")
    
    def update_status(self, message, color="black"):
        """Update status bar."""
        self.status_label.config(text=message, fg=color)
    
    def connection_dialog(self):
        """Show connection dialog."""
        dialog = tk.Toplevel(self.root)
        dialog.title("Database Connection")
        dialog.geometry("500x300")
        dialog.configure(bg='#f0f0f0')
        
        tk.Label(
            dialog,
            text="Enter Neon Connection String:",
            font=('Arial', 12, 'bold'),
            bg='#f0f0f0'
        ).pack(pady=10)
        
        conn_entry = tk.Entry(dialog, width=60, font=('Arial', 10))
        conn_entry.pack(pady=10, padx=20)
        
        # Pre-fill if available
        conn_str = os.getenv('NEON_CONNECTION_STRING', '')
        if conn_str:
            conn_entry.insert(0, conn_str)
        
        def connect():
            conn_str = conn_entry.get().strip()
            if not conn_str:
                messagebox.showerror("Error", "Please enter a connection string")
                return
            
            try:
                config = parse_neon_connection_string(conn_str)
                success, message = self.db.connect(config)
                if success:
                    self.update_status("Connected", "green")
                    messagebox.showinfo("Success", "Connected successfully!")
                    dialog.destroy()
                else:
                    messagebox.showerror("Error", message)
            except Exception as e:
                messagebox.showerror("Error", f"Invalid connection string: {e}")
        
        tk.Button(
            dialog,
            text="Connect",
            command=connect,
            bg='#3498db',
            fg='white',
            font=('Arial', 11),
            padx=20,
            pady=5
        ).pack(pady=10)
    
    def clear_results(self):
        """Clear results display."""
        for item in self.tree.get_children():
            self.tree.delete(item)
        self.tree['columns'] = ()
        self.explain_text.pack_forget()
        self.tree.master.pack(fill=tk.BOTH, expand=True)
    
    def display_table(self, columns, rows, title):
        """Display query results in table."""
        self.clear_results()
        self.results_title.config(text=title)
        self.explain_text.pack_forget()
        self.tree.master.pack(fill=tk.BOTH, expand=True)
        
        if not columns or not rows:
            return
        
        # Configure columns
        self.tree['columns'] = columns
        self.tree['show'] = 'headings'
        
        # Set column headings and widths
        for col in columns:
            self.tree.heading(col, text=col)
            self.tree.column(col, width=150, anchor=tk.W)
        
        # Insert rows
        for row in rows:
            self.tree.insert('', tk.END, values=row)
    
    def display_text(self, text, title):
        """Display text results (for EXPLAIN) with color coding."""
        self.clear_results()
        self.results_title.config(text=title)
        self.tree.master.pack_forget()
        self.explain_text.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        self.explain_text.delete(1.0, tk.END)
        
        # Configure text tags for colors
        self.explain_text.tag_config('header', foreground='#3498db', font=('Courier', 11, 'bold'))
        self.explain_text.tag_config('operation', foreground='#2ecc71', font=('Courier', 10, 'bold'))
        self.explain_text.tag_config('metric', foreground='#f39c12', font=('Courier', 10))
        self.explain_text.tag_config('detail', foreground='#95a5a6', font=('Courier', 9))
        self.explain_text.tag_config('insight', foreground='#e74c3c', font=('Courier', 10, 'bold'))
        self.explain_text.tag_config('separator', foreground='#7f8c8d', font=('Courier', 10))
        
        # Insert text with color coding
        lines = text.split('\n')
        for line in lines:
            if '=' * 80 in line or '─' * 80 in line:
                self.explain_text.insert(tk.END, line + '\n', 'separator')
            elif 'QUERY EXECUTION PLAN' in line or 'KEY INSIGHTS' in line:
                self.explain_text.insert(tk.END, line + '\n', 'header')
            elif 'PLANNING TIME:' in line or 'EXECUTION TIME:' in line:
                self.explain_text.insert(tk.END, line + '\n', 'insight')
            elif any(op in line for op in ['🔝', '📊', '🔗', '📖', '⚡', '🗂️']):
                self.explain_text.insert(tk.END, line + '\n', 'operation')
            elif any(m in line for m in ['💰 Cost:', '⏱️', '📈 Rows:', '💾 Memory:', '💿 Buffers:']):
                self.explain_text.insert(tk.END, line + '\n', 'metric')
            elif line.startswith('  •') or line.startswith('💡'):
                self.explain_text.insert(tk.END, line + '\n', 'insight')
            elif line.startswith('   ') and any(k in line for k in ['🔍', '🔑', '🔗', '📊']):
                self.explain_text.insert(tk.END, line + '\n', 'detail')
            else:
                self.explain_text.insert(tk.END, line + '\n')
    
    def show_customer_summary(self):
        """Show customer summary report."""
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
            LIMIT 50;
        """
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                self.display_table(columns, rows, "Customer Summary Report (Top 50)")
            else:
                messagebox.showinfo("Info", "No data found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_branch_summary(self):
        """Show branch transaction summary."""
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
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                self.display_table(columns, rows, "Branch Transaction Summary")
            else:
                messagebox.showinfo("Info", "No data found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_recent_transactions(self):
        """Show recent transactions dialog."""
        dialog = tk.Toplevel(self.root)
        dialog.title("Recent Transactions")
        dialog.geometry("400x150")
        dialog.configure(bg='#f0f0f0')
        
        tk.Label(
            dialog,
            text="Enter Account ID:",
            font=('Arial', 12),
            bg='#f0f0f0'
        ).pack(pady=10)
        
        account_entry = tk.Entry(dialog, width=20, font=('Arial', 12))
        account_entry.pack(pady=10)
        account_entry.focus()
        
        def fetch_transactions():
            try:
                account_id = int(account_entry.get().strip())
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
                    LIMIT 20;
                """
                
                success, rows, columns = self.db.execute_query(query, (account_id,))
                if success:
                    if rows:
                        self.display_table(columns, rows, f"Recent Transactions for Account {account_id}")
                        dialog.destroy()
                    else:
                        messagebox.showinfo("Info", f"No transactions found for Account ID {account_id}")
                else:
                    messagebox.showerror("Error", f"Query failed: {rows}")
            except ValueError:
                messagebox.showerror("Error", "Please enter a valid Account ID (number)")
        
        tk.Button(
            dialog,
            text="Fetch Transactions",
            command=fetch_transactions,
            bg='#3498db',
            fg='white',
            font=('Arial', 11),
            padx=20,
            pady=5
        ).pack(pady=10)
        
        # Bind Enter key
        account_entry.bind('<Return>', lambda e: fetch_transactions())
    
    def parse_explain_output(self, explain_text):
        """Parse EXPLAIN output into structured format."""
        lines = explain_text.split('\n')
        parsed = []
        current_level = 0
        stack = []
        
        for line in lines:
            if not line.strip():
                continue
            
            # Calculate indentation level
            indent = len(line) - len(line.lstrip())
            level = indent // 2
            
            # Clean the line
            clean_line = line.strip()
            
            # Extract operation type
            operation = None
            if '->' in clean_line:
                operation = clean_line.split('->')[1].strip().split()[0] if '->' in clean_line else clean_line.split()[0]
            else:
                operation = clean_line.split()[0] if clean_line.split() else clean_line
            
            # Extract metrics
            metrics = {}
            if 'cost=' in clean_line:
                cost_match = clean_line.split('cost=')[1].split()[0] if 'cost=' in clean_line else None
                if cost_match:
                    metrics['cost'] = cost_match.rstrip(')')
            
            if 'actual time=' in clean_line:
                time_match = clean_line.split('actual time=')[1].split()[0] if 'actual time=' in clean_line else None
                if time_match:
                    metrics['actual_time'] = time_match.rstrip(')')
            
            if 'rows=' in clean_line:
                rows_match = clean_line.split('rows=')[1].split()[0] if 'rows=' in clean_line else None
                if rows_match:
                    metrics['rows'] = rows_match.rstrip(')')
            
            if 'Execution Time:' in clean_line:
                metrics['execution_time'] = clean_line.split('Execution Time:')[1].strip()
            
            if 'Planning Time:' in clean_line:
                metrics['planning_time'] = clean_line.split('Planning Time:')[1].strip()
            
            parsed.append({
                'level': level,
                'line': clean_line,
                'operation': operation,
                'metrics': metrics,
                'full_text': clean_line
            })
        
        return parsed
    
    def format_explain_visual(self, explain_text):
        """Format EXPLAIN output for visual display."""
        parsed = self.parse_explain_output(explain_text)
        
        # Operation icons and colors
        operation_styles = {
            'Limit': ('🔝', '#e74c3c'),
            'Sort': ('📊', '#f39c12'),
            'Hash Join': ('🔗', '#3498db'),
            'Seq Scan': ('📖', '#9b59b6'),
            'Index Scan': ('⚡', '#2ecc71'),
            'Hash': ('🗂️', '#16a085'),
            'Planning': ('📋', '#34495e'),
            'Execution': ('✅', '#27ae60')
        }
        
        formatted_lines = []
        formatted_lines.append("=" * 80)
        formatted_lines.append("📊 QUERY EXECUTION PLAN - VISUAL ANALYSIS")
        formatted_lines.append("=" * 80)
        formatted_lines.append("")
        
        for item in parsed:
            level = item['level']
            operation = item['operation']
            full_text = item['full_text']
            metrics = item['metrics']
            
            # Get icon and color
            icon, color = operation_styles.get(operation, ('•', '#7f8c8d'))
            
            # Indentation
            indent = "  " * level
            
            # Format the line
            if level == 0 and ('Planning' in full_text or 'Execution' in full_text):
                # Special formatting for summary lines
                formatted_lines.append("")
                formatted_lines.append(f"{'─' * 80}")
                if 'Planning Time:' in full_text:
                    time_val = metrics.get('planning_time', 'N/A')
                    formatted_lines.append(f"📋 PLANNING TIME: {time_val}")
                elif 'Execution Time:' in full_text:
                    time_val = metrics.get('execution_time', 'N/A')
                    formatted_lines.append(f"✅ EXECUTION TIME: {time_val}")
                formatted_lines.append(f"{'─' * 80}")
            else:
                # Operation line
                line_parts = []
                
                # Icon and operation
                line_parts.append(f"{indent}{icon} {operation}")
                
                # Add metrics
                if 'cost' in metrics:
                    line_parts.append(f"💰 Cost: {metrics['cost']}")
                if 'actual_time' in metrics:
                    line_parts.append(f"⏱️  Time: {metrics['actual_time']} ms")
                if 'rows' in metrics:
                    line_parts.append(f"📈 Rows: {metrics['rows']}")
                
                formatted_lines.append(" | ".join(line_parts))
                
                # Add details if present
                if 'Sort Method' in full_text:
                    method = full_text.split('Sort Method:')[1].split()[0] if 'Sort Method:' in full_text else ''
                    memory = full_text.split('Memory:')[1].split()[0] if 'Memory:' in full_text else ''
                    if method:
                        formatted_lines.append(f"{indent}   📊 Method: {method} | 💾 Memory: {memory}")
                
                if 'Hash Cond:' in full_text:
                    cond = full_text.split('Hash Cond:')[1].strip() if 'Hash Cond:' in full_text else ''
                    if cond:
                        formatted_lines.append(f"{indent}   🔗 Condition: {cond}")
                
                if 'Filter:' in full_text:
                    filter_text = full_text.split('Filter:')[1].strip() if 'Filter:' in full_text else ''
                    if filter_text:
                        formatted_lines.append(f"{indent}   🔍 Filter: {filter_text}")
                
                if 'Sort Key:' in full_text:
                    key = full_text.split('Sort Key:')[1].strip() if 'Sort Key:' in full_text else ''
                    if key:
                        formatted_lines.append(f"{indent}   🔑 Sort Key: {key}")
                
                if 'Buffers:' in full_text:
                    buffers = full_text.split('Buffers:')[1].strip() if 'Buffers:' in full_text else ''
                    if buffers:
                        formatted_lines.append(f"{indent}   💿 Buffers: {buffers}")
        
        formatted_lines.append("")
        formatted_lines.append("=" * 80)
        formatted_lines.append("💡 KEY INSIGHTS:")
        formatted_lines.append("  • Look for 'Seq Scan' vs 'Index Scan' (Index is faster)")
        formatted_lines.append("  • Lower execution time = better performance")
        formatted_lines.append("  • Check buffer hits (shared hit) vs reads (disk I/O)")
        formatted_lines.append("  • Hash Join is efficient for large datasets")
        formatted_lines.append("=" * 80)
        
        return '\n'.join(formatted_lines)
    
    def show_optimization(self):
        """Show query optimization demo with visual formatting."""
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
        
        success, rows, columns = self.db.execute_query(explain_query)
        if success:
            if rows:
                plan_text = '\n'.join([row[0] for row in rows])
                formatted_text = self.format_explain_visual(plan_text)
                self.display_text(formatted_text, "⚡ Query Execution Plan - Visual Analysis")
            else:
                messagebox.showinfo("Info", "No execution plan returned")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_add_customer(self):
        """Show add new customer dialog with account creation."""
        if not self.db.conn:
            messagebox.showerror("Error", "Not connected to database. Please connect first.")
            return
        
        dialog = tk.Toplevel(self.root)
        dialog.title("Add New Customer & Account")
        dialog.geometry("600x700")
        dialog.configure(bg='#f0f0f0')
        
        # Scrollable frame
        canvas = tk.Canvas(dialog, bg='#f0f0f0')
        scrollbar = ttk.Scrollbar(dialog, orient="vertical", command=canvas.yview)
        scrollable_frame = tk.Frame(canvas, bg='#f0f0f0')
        
        scrollable_frame.bind(
            "<Configure>",
            lambda e: canvas.configure(scrollregion=canvas.bbox("all"))
        )
        
        canvas.create_window((0, 0), window=scrollable_frame, anchor="nw")
        canvas.configure(yscrollcommand=scrollbar.set)
        
        # Title
        title_label = tk.Label(
            scrollable_frame,
            text="➕ Add New Customer & Account",
            font=('Arial', 16, 'bold'),
            bg='#f0f0f0',
            pady=10
        )
        title_label.pack()
        
        # Customer Information Section
        customer_frame = tk.LabelFrame(
            scrollable_frame,
            text="Customer Information",
            font=('Arial', 12, 'bold'),
            bg='#f0f0f0',
            padx=20,
            pady=15
        )
        customer_frame.pack(fill=tk.X, padx=20, pady=10)
        
        # Form fields
        fields = [
            ('First Name', 'first_name', True),
            ('Last Name', 'last_name', True),
            ('Email', 'email', True),
            ('Phone', 'phone', True),
            ('Date of Birth (YYYY-MM-DD)', 'date_of_birth', True),
            ('Address', 'address', False),
            ('City', 'city', False),
            ('State', 'state', False),
            ('ZIP Code', 'zip', False),
        ]
        
        entries = {}
        for label, key, required in fields:
            frame = tk.Frame(customer_frame, bg='#f0f0f0')
            frame.pack(fill=tk.X, pady=5)
            
            tk.Label(
                frame,
                text=f"{label}{' *' if required else ''}:",
                font=('Arial', 10),
                bg='#f0f0f0',
                width=20,
                anchor='w'
            ).pack(side=tk.LEFT)
            
            entry = tk.Entry(frame, font=('Arial', 10), width=30)
            entry.pack(side=tk.LEFT, padx=10)
            entries[key] = entry
        
        # Account Information Section
        account_frame = tk.LabelFrame(
            scrollable_frame,
            text="Account Information",
            font=('Arial', 12, 'bold'),
            bg='#f0f0f0',
            padx=20,
            pady=15
        )
        account_frame.pack(fill=tk.X, padx=20, pady=10)
        
        # Branch selection
        branch_frame = tk.Frame(account_frame, bg='#f0f0f0')
        branch_frame.pack(fill=tk.X, pady=5)
        tk.Label(
            branch_frame,
            text="Branch *:",
            font=('Arial', 10),
            bg='#f0f0f0',
            width=20,
            anchor='w'
        ).pack(side=tk.LEFT)
        
        branch_combo = ttk.Combobox(branch_frame, font=('Arial', 10), width=27, state='readonly')
        branch_combo.pack(side=tk.LEFT, padx=10)
        
        # Load branches
        success, rows, _ = self.db.execute_query("SELECT branch_id, branch_name, branch_city FROM branch ORDER BY branch_name")
        if success and rows:
            branch_combo['values'] = [f"{row[1]} ({row[2]})" for row in rows]
            branch_combo.current(0)
        entries['branch_id'] = branch_combo
        
        # Account type
        type_frame = tk.Frame(account_frame, bg='#f0f0f0')
        type_frame.pack(fill=tk.X, pady=5)
        tk.Label(
            type_frame,
            text="Account Type *:",
            font=('Arial', 10),
            bg='#f0f0f0',
            width=20,
            anchor='w'
        ).pack(side=tk.LEFT)
        
        account_type_combo = ttk.Combobox(
            type_frame,
            values=['Savings', 'Checking', 'Fixed Deposit'],
            font=('Arial', 10),
            width=27,
            state='readonly'
        )
        account_type_combo.pack(side=tk.LEFT, padx=10)
        account_type_combo.current(0)
        entries['account_type'] = account_type_combo
        
        # Opening balance
        balance_frame = tk.Frame(account_frame, bg='#f0f0f0')
        balance_frame.pack(fill=tk.X, pady=5)
        tk.Label(
            balance_frame,
            text="Opening Balance *:",
            font=('Arial', 10),
            bg='#f0f0f0',
            width=20,
            anchor='w'
        ).pack(side=tk.LEFT)
        
        balance_entry = tk.Entry(balance_frame, font=('Arial', 10), width=30)
        balance_entry.insert(0, '0.00')
        balance_entry.pack(side=tk.LEFT, padx=10)
        entries['balance'] = balance_entry
        
        # Buttons
        button_frame = tk.Frame(scrollable_frame, bg='#f0f0f0')
        button_frame.pack(pady=20)
        
        def save_customer():
            try:
                # Get branch ID
                branch_selection = branch_combo.get()
                branch_id = None
                if success and rows:
                    for row in rows:
                        if f"{row[1]} ({row[2]})" == branch_selection:
                            branch_id = row[0]
                            break
                
                if not branch_id:
                    messagebox.showerror("Error", "Please select a branch")
                    return
                
                # Validate required fields
                required_fields = ['first_name', 'last_name', 'email', 'phone', 'date_of_birth']
                for field in required_fields:
                    if not entries[field].get().strip():
                        messagebox.showerror("Error", f"Please fill in {field.replace('_', ' ').title()}")
                        return
                
                # Get balance
                try:
                    balance = float(entries['balance'].get().strip() or '0')
                    if balance < 0:
                        raise ValueError("Balance cannot be negative")
                except ValueError:
                    messagebox.showerror("Error", "Please enter a valid balance (number >= 0)")
                    return
                
                # Insert customer (note: address fields not in schema, so we'll skip them for now)
                # If you want to add address fields, we'd need to alter the schema
                customer_query = """
                    INSERT INTO customer (first_name, last_name, email, phone, date_of_birth, registration_date)
                    VALUES (%s, %s, %s, %s, %s, CURRENT_DATE)
                    RETURNING customer_id;
                """
                
                cur = self.db.conn.cursor()
                cur.execute(customer_query, (
                    entries['first_name'].get().strip(),
                    entries['last_name'].get().strip(),
                    entries['email'].get().strip(),
                    entries['phone'].get().strip(),
                    entries['date_of_birth'].get().strip()
                ))
                customer_id = cur.fetchone()[0]
                
                # Insert account
                account_query = """
                    INSERT INTO account (customer_id, branch_id, account_type, balance, opened_date, status)
                    VALUES (%s, %s, %s, %s, CURRENT_DATE, 'Active')
                    RETURNING account_id;
                """
                
                cur.execute(account_query, (
                    customer_id,
                    branch_id,
                    account_type_combo.get(),
                    balance
                ))
                account_id = cur.fetchone()[0]
                
                self.db.conn.commit()
                cur.close()
                
                messagebox.showinfo(
                    "Success",
                    f"Customer and Account created successfully!\n\n"
                    f"Customer ID: {customer_id}\n"
                    f"Account ID: {account_id}\n"
                    f"Account Type: {account_type_combo.get()}\n"
                    f"Balance: ${balance:,.2f}"
                )
                dialog.destroy()
                
            except psycopg2.IntegrityError as e:
                self.db.conn.rollback()
                if 'email' in str(e).lower():
                    messagebox.showerror("Error", "Email already exists. Please use a different email.")
                else:
                    messagebox.showerror("Error", f"Database error: {e}")
            except Exception as e:
                if self.db.conn:
                    self.db.conn.rollback()
                messagebox.showerror("Error", f"Error creating customer: {e}")
        
        tk.Button(
            button_frame,
            text="Save Customer & Account",
            command=save_customer,
            bg='#27ae60',
            fg='white',
            font=('Arial', 12, 'bold'),
            padx=20,
            pady=10
        ).pack(side=tk.LEFT, padx=10)
        
        tk.Button(
            button_frame,
            text="Cancel",
            command=dialog.destroy,
            bg='#e74c3c',
            fg='white',
            font=('Arial', 12),
            padx=20,
            pady=10
        ).pack(side=tk.LEFT, padx=10)
        
        canvas.pack(side="left", fill="both", expand=True)
        scrollbar.pack(side="right", fill="y")
    
    def show_db_structure_menu(self):
        """Show database structure menu dialog."""
        dialog = tk.Toplevel(self.root)
        dialog.title("Database Structure")
        dialog.geometry("400x300")
        dialog.configure(bg='#f0f0f0')
        
        tk.Label(
            dialog,
            text="🗄️ Database Structure",
            font=('Arial', 16, 'bold'),
            bg='#f0f0f0',
            pady=20
        ).pack()
        
        options = [
            ("📋 View Tables", self.show_tables),
            ("⚡ View Indexes", self.show_indexes),
            ("👁️ View Views", self.show_views),
            ("🔢 View Sequences", self.show_sequences),
            ("📊 ER Diagram", self.show_er_diagram),
        ]
        
        for text, command in options:
            btn = tk.Button(
                dialog,
                text=text,
                command=lambda cmd=command: (dialog.destroy(), cmd()),
                bg='white',
                fg='black',
                font=('Arial', 11),
                relief=tk.FLAT,
                cursor='hand2',
                pady=10,
                padx=20,
                width=25
            )
            btn.pack(pady=5)
    
    def show_tables(self):
        """Show all tables with column information."""
        query = """
            SELECT 
                table_name,
                column_name,
                data_type,
                is_nullable,
                column_default
            FROM information_schema.columns
            WHERE table_schema = 'public'
            ORDER BY table_name, ordinal_position;
        """
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                # Group by table
                tables = {}
                for row in rows:
                    table_name = row[0]
                    if table_name not in tables:
                        tables[table_name] = []
                    tables[table_name].append(row[1:])
                
                # Format output
                output = []
                output.append("=" * 80)
                output.append("📋 DATABASE TABLES & COLUMNS")
                output.append("=" * 80)
                output.append("")
                
                for table_name, cols in tables.items():
                    output.append(f"📊 TABLE: {table_name}")
                    output.append("-" * 80)
                    output.append(f"{'Column Name':<25} {'Type':<20} {'Nullable':<10} {'Default'}")
                    output.append("-" * 80)
                    for col in cols:
                        col_name, data_type, nullable, default = col
                        default_str = str(default)[:30] if default else 'None'
                        output.append(f"{col_name:<25} {data_type:<20} {nullable:<10} {default_str}")
                    output.append("")
                
                self.display_text('\n'.join(output), "Database Tables")
            else:
                messagebox.showinfo("Info", "No tables found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_indexes(self):
        """Show all indexes with details."""
        query = """
            SELECT 
                schemaname,
                tablename,
                indexname,
                indexdef
            FROM pg_indexes
            WHERE schemaname = 'public'
            ORDER BY tablename, indexname;
        """
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                output = []
                output.append("=" * 80)
                output.append("⚡ DATABASE INDEXES")
                output.append("=" * 80)
                output.append("")
                
                current_table = None
                for row in rows:
                    schema, table, index, definition = row
                    if table != current_table:
                        if current_table is not None:
                            output.append("")
                        output.append(f"📊 TABLE: {table}")
                        output.append("-" * 80)
                        current_table = table
                    
                    output.append(f"  ⚡ Index: {index}")
                    output.append(f"     Definition: {definition}")
                    output.append("")
                
                self.display_text('\n'.join(output), "Database Indexes")
            else:
                messagebox.showinfo("Info", "No indexes found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_views(self):
        """Show all views with definitions."""
        query = """
            SELECT 
                table_name,
                view_definition
            FROM information_schema.views
            WHERE table_schema = 'public'
            ORDER BY table_name;
        """
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                output = []
                output.append("=" * 80)
                output.append("👁️ DATABASE VIEWS")
                output.append("=" * 80)
                output.append("")
                
                for row in rows:
                    view_name, definition = row
                    output.append(f"👁️ VIEW: {view_name}")
                    output.append("-" * 80)
                    # Format definition (wrap long lines)
                    def_lines = definition.split(' ')
                    line = ""
                    for word in def_lines:
                        if len(line + word) > 75:
                            output.append(f"   {line}")
                            line = word + " "
                        else:
                            line += word + " "
                    if line:
                        output.append(f"   {line}")
                    output.append("")
                
                self.display_text('\n'.join(output), "Database Views")
            else:
                messagebox.showinfo("Info", "No views found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_sequences(self):
        """Show all sequences."""
        query = """
            SELECT 
                sequence_name,
                data_type,
                start_value,
                increment,
                maximum_value,
                minimum_value
            FROM information_schema.sequences
            WHERE sequence_schema = 'public'
            ORDER BY sequence_name;
        """
        
        success, rows, columns = self.db.execute_query(query)
        if success:
            if rows:
                output = []
                output.append("=" * 80)
                output.append("🔢 DATABASE SEQUENCES")
                output.append("=" * 80)
                output.append("")
                output.append(f"{'Sequence Name':<30} {'Type':<15} {'Start':<10} {'Increment':<10} {'Min':<15} {'Max'}")
                output.append("-" * 80)
                
                for row in rows:
                    seq_name, data_type, start, inc, max_val, min_val = row
                    output.append(f"{seq_name:<30} {data_type:<15} {start:<10} {inc:<10} {min_val or 'None':<15} {max_val or 'None'}")
                
                self.display_text('\n'.join(output), "Database Sequences")
            else:
                messagebox.showinfo("Info", "No sequences found")
        else:
            messagebox.showerror("Error", f"Query failed: {rows}")
    
    def show_er_diagram(self):
        """Show Entity-Relationship diagram (text-based)."""
        # Get relationships
        fk_query = """
            SELECT
                tc.table_name,
                kcu.column_name,
                ccu.table_name AS foreign_table_name,
                ccu.column_name AS foreign_column_name
            FROM information_schema.table_constraints AS tc
            JOIN information_schema.key_column_usage AS kcu
              ON tc.constraint_name = kcu.constraint_name
            JOIN information_schema.constraint_column_usage AS ccu
              ON ccu.constraint_name = tc.constraint_name
            WHERE tc.constraint_type = 'FOREIGN KEY'
              AND tc.table_schema = 'public'
            ORDER BY tc.table_name;
        """
        
        success, fk_rows, _ = self.db.execute_query(fk_query)
        
        # Get tables
        tables_query = """
            SELECT table_name
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_type = 'BASE TABLE'
            ORDER BY table_name;
        """
        
        success2, table_rows, _ = self.db.execute_query(tables_query)
        
        if success and success2:
            output = []
            output.append("=" * 80)
            output.append("📊 ENTITY-RELATIONSHIP DIAGRAM")
            output.append("=" * 80)
            output.append("")
            
            # Text-based ER diagram
            output.append("ENTITIES (Tables):")
            output.append("-" * 80)
            if table_rows:
                for table_row in table_rows:
                    output.append(f"  📋 {table_row[0]}")
            output.append("")
            
            output.append("RELATIONSHIPS (Foreign Keys):")
            output.append("-" * 80)
            if fk_rows:
                for fk_row in fk_rows:
                    table, col, ref_table, ref_col = fk_row
                    output.append(f"  {table}.{col} ──→ {ref_table}.{ref_col}")
            output.append("")
            
            # Visual representation
            output.append("VISUAL REPRESENTATION:")
            output.append("-" * 80)
            output.append("")
            output.append("Branch (1) ──< (M) Account (M) >── (1) Customer")
            output.append("                │")
            output.append("                │ (1)")
            output.append("                │")
            output.append("                ▼")
            output.append("         Bank_Transaction (M)")
            output.append("")
            output.append("Legend:")
            output.append("  (1) = One")
            output.append("  (M) = Many")
            output.append("  ──< = One-to-Many")
            output.append("  >── = Many-to-One")
            output.append("")
            
            # Mermaid diagram (can be copied to mermaid.live)
            output.append("=" * 80)
            output.append("MERMAID DIAGRAM (Copy to https://mermaid.live):")
            output.append("=" * 80)
            output.append("")
            output.append("```mermaid")
            output.append("erDiagram")
            output.append("    BRANCH ||--o{ ACCOUNT : has")
            output.append("    CUSTOMER ||--o{ ACCOUNT : owns")
            output.append("    ACCOUNT ||--o{ BANK_TRANSACTION : has")
            output.append("")
            output.append("    BRANCH {")
            output.append("        int branch_id PK")
            output.append("        string branch_name")
            output.append("        string branch_city")
            output.append("        string branch_state")
            output.append("        date established_date")
            output.append("    }")
            output.append("")
            output.append("    CUSTOMER {")
            output.append("        int customer_id PK")
            output.append("        string first_name")
            output.append("        string last_name")
            output.append("        string email UK")
            output.append("        string phone")
            output.append("        date date_of_birth")
            output.append("        date registration_date")
            output.append("    }")
            output.append("")
            output.append("    ACCOUNT {")
            output.append("        int account_id PK")
            output.append("        int customer_id FK")
            output.append("        int branch_id FK")
            output.append("        string account_type")
            output.append("        decimal balance")
            output.append("        date opened_date")
            output.append("        string status")
            output.append("    }")
            output.append("")
            output.append("    BANK_TRANSACTION {")
            output.append("        int transaction_id PK")
            output.append("        int account_id FK")
            output.append("        string transaction_type")
            output.append("        decimal amount")
            output.append("        timestamp transaction_date")
            output.append("        string status")
            output.append("        string description")
            output.append("    }")
            output.append("```")
            output.append("")
            output.append("=" * 80)
            
            self.display_text('\n'.join(output), "Entity-Relationship Diagram")
        else:
            messagebox.showerror("Error", "Failed to retrieve database structure")

# ====================================================
# MAIN
# ====================================================

def main():
    """Main entry point."""
    root = tk.Tk()
    app = BankingGUI(root)
    root.mainloop()

if __name__ == "__main__":
    main()
