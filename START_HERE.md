# Quick Start Guide - Issue Tracker API

## Step 1: Install Python (if not already installed)

### Check if Python is installed:
```powershell
python --version
```

If you get an error, install Python:

1. **Download Python 3.10+ from**: https://www.python.org/downloads/
2. **During installation, check**: "Add Python to PATH"
3. **Or install from Microsoft Store**: Search for "Python" in Microsoft Store

### After installing Python, restart your terminal/PowerShell

## Step 2: Verify Python Installation

```powershell
python --version
pip --version
```

Both commands should work without errors.

## Step 3: Create Virtual Environment (Recommended)

```powershell
# Navigate to project directory (if not already there)
cd "D:\Task\Heaven Designs"

# Create virtual environment
python -m venv venv

# Activate virtual environment
.\venv\Scripts\Activate.ps1

# If you get execution policy error, run this first:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

You should see `(venv)` at the beginning of your prompt.

## Step 4: Install Dependencies

```powershell
# Make sure virtual environment is activated (you should see (venv))
pip install -r requirements.txt
```

This will install:
- FastAPI
- Uvicorn
- SQLAlchemy
- Alembic
- pytest
- And all other dependencies

## Step 5: Set Up Database

### Option A: Use PostgreSQL (Production)

1. **Install PostgreSQL** (if not installed): https://www.postgresql.org/download/windows/

2. **Create database**:
   ```sql
   CREATE DATABASE issue_tracker;
   ```

3. **Create `.env` file** in project root:
   ```env
   DATABASE_URL=postgresql://username:password@localhost:5432/issue_tracker
   SECRET_KEY=your-secret-key-here
   DEBUG=True
   ```
   Replace `username` and `password` with your PostgreSQL credentials.

4. **Run migrations**:
   ```powershell
   alembic upgrade head
   ```

### Option B: Use SQLite for Testing/Development (Quick Start)

For quick testing without PostgreSQL setup:

1. **Create `.env` file**:
   ```env
   DATABASE_URL=sqlite:///./issue_tracker.db
   SECRET_KEY=your-secret-key-here
   DEBUG=True
   ```

2. **Update `app/database.py`** temporarily to handle SQLite (tests already handle this)

## Step 6: Run the Application

```powershell
# Make sure virtual environment is activated
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Or use Python directly:
```powershell
python -m uvicorn app.main:app --reload
```

The API will be available at:
- **API**: http://localhost:8000
- **Interactive Docs**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## Step 7: Run Tests (Optional)

```powershell
# Run all tests
pytest

# Run with coverage
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_issues.py

# Run with verbose output
pytest -v
```

## Troubleshooting

### Issue: "python is not recognized"
**Solution**: 
- Reinstall Python and check "Add Python to PATH"
- Or find Python installation and add to PATH manually:
  ```powershell
  # Find Python path
  where.exe python
  
  # Add to PATH (run as Administrator)
  [Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Python312;C:\Python312\Scripts", [EnvironmentVariableTarget]::Machine)
  ```

### Issue: "pip is not recognized"
**Solution**: Same as above - ensure Python Scripts directory is in PATH

### Issue: "Execution Policy" error when activating venv
**Solution**:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Issue: "ModuleNotFoundError" when running
**Solution**: Make sure virtual environment is activated and dependencies are installed:
```powershell
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### Issue: Database connection error
**Solution**: 
- Check `.env` file exists and has correct DATABASE_URL
- For PostgreSQL: Ensure PostgreSQL service is running
- For SQLite: Ensure file path is correct

### Issue: Alembic migration errors
**Solution**:
```powershell
# Check alembic.ini has correct database URL
# Or set it explicitly:
$env:DATABASE_URL="postgresql://user:pass@localhost:5432/issue_tracker"
alembic upgrade head
```

## Quick Commands Reference

```powershell
# Activate virtual environment
.\venv\Scripts\Activate.ps1

# Install dependencies
pip install -r requirements.txt

# Run application
uvicorn app.main:app --reload

# Run tests
pytest

# Run migrations
alembic upgrade head

# Create new migration
alembic revision --autogenerate -m "Description"
```

## Next Steps

1. Open http://localhost:8000/docs to explore the API
2. Try creating an issue using the interactive documentation
3. Run tests to verify everything works: `pytest`
4. Check the main README.md for API usage examples

