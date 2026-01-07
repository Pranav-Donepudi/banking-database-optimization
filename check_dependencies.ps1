Write-Host "=========================================="
Write-Host "Dependency Check (PowerShell)"
Write-Host "=========================================="
Write-Host ""

# ---------- 1. Check for psql ----------
Write-Host "1. Checking for psql (PostgreSQL client)..."
$psql = Get-Command psql -ErrorAction SilentlyContinue
if ($psql) {
    Write-Host "   ✓ psql found: $(psql --version)"
} else {
    Write-Host "   ✗ psql not found!"
    Write-Host "   Install PostgreSQL and ensure psql is in PATH"
    exit 1
}
Write-Host ""

# ---------- 2. Check for Python ----------
Write-Host "2. Checking for Python..."
$pythonCmd = $null

if (Get-Command python -ErrorAction SilentlyContinue) {
    $pythonCmd = "python"
} elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    $pythonCmd = "python3"
}

if ($pythonCmd) {
    Write-Host "   ✓ Python found: $(& $pythonCmd --version)"
} else {
    Write-Host "   ✗ Python not found!"
    Write-Host "   Install Python 3.7+ from https://www.python.org/"
    exit 1
}
Write-Host ""

# ---------- 3. Check Python version ----------
Write-Host "3. Checking Python version..."
$version = & $pythonCmd -c "import sys; print(sys.version_info.major, sys.version_info.minor)"
$major, $minor = $version -split " "

if ($major -ge 3 -and $minor -ge 7) {
    Write-Host "   ✓ Python version $major.$minor is compatible (requires 3.7+)"
} else {
    Write-Host "   ✗ Python version $major.$minor is too old"
    exit 1
}
Write-Host ""

# ---------- 4. Check for pip ----------
Write-Host "4. Checking for pip..."
$pipCmd = $null

if (Get-Command pip -ErrorAction SilentlyContinue) {
    $pipCmd = "pip"
} elseif (Get-Command pip3 -ErrorAction SilentlyContinue) {
    $pipCmd = "pip3"
}

if ($pipCmd) {
    Write-Host "   ✓ pip found"
} else {
    Write-Host "   ✗ pip not found!"
    Write-Host "   Install pip using: python -m ensurepip --upgrade"
    exit 1
}
Write-Host ""

# ---------- 5. Python dependencies ----------
Write-Host "5. Checking Python dependencies..."
$missingDeps = $false

# psycopg2
try {
    & $pythonCmd -c "import psycopg2" | Out-Null
    Write-Host "   ✓ psycopg2 found"
} catch {
    Write-Host "   ✗ psycopg2 not found"
    Write-Host "     Install with: $pipCmd install psycopg2-binary"
    $missingDeps = $true
}

# tabulate (optional)
try {
    & $pythonCmd -c "import tabulate" | Out-Null
    Write-Host "   ✓ tabulate found"
} catch {
    Write-Host "   ⚠ tabulate not found (optional)"
}
Write-Host ""

# ---------- 6. SQL files ----------
Write-Host "6. Checking SQL script files..."
$sqlFiles = @(
    "01_schema.sql",
    "02_inserts.sql",
    "03_queries.sql",
    "04_views.sql",
    "05_indexes_explain.sql"
)

$allFilesExist = $true
foreach ($file in $sqlFiles) {
    if (Test-Path $file) {
        Write-Host "   ✓ $file found"
    } else {
        Write-Host "   ✗ $file not found!"
        $allFilesExist = $false
    }
}
Write-Host ""

# ---------- 7. Optional Python CLI ----------
Write-Host "7. Checking Python CLI files..."
if (Test-Path "cli_interaction.py") {
    Write-Host "   ✓ cli_interaction.py found"
} else {
    Write-Host "   ⚠ cli_interaction.py not found (optional)"
}

if (Test-Path "cli_interaction_neon.py") {
    Write-Host "   ✓ cli_interaction_neon.py found"
} else {
    Write-Host "   ⚠ cli_interaction_neon.py not found (optional)"
}
Write-Host ""

# ---------- 8. Neon connection string ----------
Write-Host "8. Checking Neon connection string..."
if (-not $env:NEON_CONNECTION_STRING) {
    Write-Host "   ⚠ NEON_CONNECTION_STRING not set"
    Write-Host "   Set it using:"
    Write-Host "   `$env:NEON_CONNECTION_STRING = 'postgresql://user:password@host/db?sslmode=require'"
} else {
    Write-Host "   ✓ NEON_CONNECTION_STRING is set"
    Write-Host "   Testing connection..."
    try {
        psql $env:NEON_CONNECTION_STRING -c "SELECT 1;" | Out-Null
        Write-Host "   ✓ Connection test successful!"
    } catch {
        Write-Host "   ⚠ Connection test failed"
    }
}
Write-Host ""

# ---------- Summary ----------
Write-Host "=========================================="
Write-Host "Summary"
Write-Host "=========================================="

if (-not $missingDeps -and $allFilesExist) {
    Write-Host "✓ All required dependencies are installed!"
} else {
    Write-Host "⚠ Some dependencies are missing or files not found."
    if ($missingDeps) {
        Write-Host "Install missing Python dependencies:"
        Write-Host "  $pipCmd install -r requirements.txt"
    }
}
