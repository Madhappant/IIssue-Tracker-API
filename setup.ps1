# PowerShell Setup Script for Issue Tracker API
# Run this script to set up the project

Write-Host "=== Issue Tracker API Setup ===" -ForegroundColor Green
Write-Host ""

# Check Python installation
Write-Host "Checking Python installation..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✓ Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Python not found!" -ForegroundColor Red
    Write-Host "Please install Python 3.10+ from https://www.python.org/downloads/" -ForegroundColor Red
    Write-Host "Make sure to check 'Add Python to PATH' during installation" -ForegroundColor Red
    exit 1
}

# Check pip
Write-Host "Checking pip installation..." -ForegroundColor Yellow
try {
    $pipVersion = python -m pip --version 2>&1
    Write-Host "✓ pip found: $pipVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ pip not found!" -ForegroundColor Red
    Write-Host "Installing pip..." -ForegroundColor Yellow
    python -m ensurepip --upgrade
}

# Create virtual environment
Write-Host ""
Write-Host "Creating virtual environment..." -ForegroundColor Yellow
if (Test-Path "venv") {
    Write-Host "✓ Virtual environment already exists" -ForegroundColor Green
} else {
    python -m venv venv
    Write-Host "✓ Virtual environment created" -ForegroundColor Green
}

# Activate virtual environment
Write-Host ""
Write-Host "Activating virtual environment..." -ForegroundColor Yellow
if ($PSVersionTable.PSVersion.Major -lt 6) {
    & ".\venv\Scripts\Activate.ps1"
} else {
    . .\venv\Scripts\Activate.ps1
}

# Check if activation was successful
if ($env:VIRTUAL_ENV) {
    Write-Host "✓ Virtual environment activated" -ForegroundColor Green
} else {
    Write-Host "⚠ Could not activate virtual environment automatically" -ForegroundColor Yellow
    Write-Host "Please run manually: .\venv\Scripts\Activate.ps1" -ForegroundColor Yellow
    Write-Host "If you get execution policy error, run:" -ForegroundColor Yellow
    Write-Host "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Cyan
}

# Upgrade pip
Write-Host ""
Write-Host "Upgrading pip..." -ForegroundColor Yellow
python -m pip install --upgrade pip

# Install dependencies
Write-Host ""
Write-Host "Installing dependencies from requirements.txt..." -ForegroundColor Yellow
python -m pip install -r requirements.txt

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Dependencies installed successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to install dependencies" -ForegroundColor Red
    exit 1
}

# Check if .env file exists
Write-Host ""
Write-Host "Checking .env file..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Write-Host "✓ .env file exists" -ForegroundColor Green
} else {
    Write-Host "⚠ .env file not found" -ForegroundColor Yellow
    Write-Host "Creating .env.example reference..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please create a .env file with the following content:" -ForegroundColor Cyan
    Write-Host "DATABASE_URL=postgresql://user:password@localhost:5432/issue_tracker" -ForegroundColor Cyan
    Write-Host "SECRET_KEY=your-secret-key-here" -ForegroundColor Cyan
    Write-Host "DEBUG=True" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Or for quick SQLite setup:" -ForegroundColor Cyan
    Write-Host "DATABASE_URL=sqlite:///./issue_tracker.db" -ForegroundColor Cyan
}

# Summary
Write-Host ""
Write-Host "=== Setup Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Create .env file with database configuration (if not done)" -ForegroundColor White
Write-Host "2. Run database migrations: alembic upgrade head" -ForegroundColor White
Write-Host "3. Start the server: uvicorn app.main:app --reload" -ForegroundColor White
Write-Host "4. Open http://localhost:8000/docs in your browser" -ForegroundColor White
Write-Host "5. Run tests: pytest" -ForegroundColor White
Write-Host ""
Write-Host "If virtual environment is not activated, run:" -ForegroundColor Yellow
Write-Host ".\venv\Scripts\Activate.ps1" -ForegroundColor Cyan

