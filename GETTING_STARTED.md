# Getting Started - Issue Tracker API

## ⚠️ Python Installation Issue Detected

Your system shows Python is available but redirects to Microsoft Store. Here's how to fix it:

## Option 1: Install Python from Microsoft Store (Easiest)

1. **Open Microsoft Store**
2. **Search for "Python 3.12"** or "Python 3.11"
3. **Click Install**
4. **Wait for installation to complete**
5. **Restart your PowerShell terminal**
6. **Verify installation:**
   ```powershell
   python --version
   ```

## Option 2: Install Python from python.org (Recommended for Development)

1. **Download Python 3.10+**: https://www.python.org/downloads/
2. **Run the installer**
3. **⚠️ IMPORTANT**: Check the box **"Add Python to PATH"** during installation
4. **Click "Install Now"**
5. **Restart your PowerShell terminal**
6. **Verify installation:**
   ```powershell
   python --version
   pip --version
   ```

## Option 3: Disable Windows Store Alias (If Python Already Installed)

If you already have Python installed elsewhere:

1. **Open Windows Settings** (Win + I)
2. **Go to**: Apps → App execution aliases
3. **Disable** the Python aliases (python.exe and python3.exe)
4. **Add your Python installation to PATH manually:**
   ```powershell
   # Find where Python is installed (usually one of these):
   # C:\Python312\
   # C:\Users\YourName\AppData\Local\Programs\Python\
   # C:\Program Files\Python312\
   
   # Then add to PATH in System Environment Variables
   ```

---

## Once Python is Working, Follow These Steps:

### Step 1: Verify Python Installation

```powershell
python --version
# Should show: Python 3.10.x or higher

pip --version
# Should show: pip version number
```

If both commands work, proceed to Step 2.

### Step 2: Navigate to Project Directory

```powershell
cd "D:\Task\Heaven Designs"
```

### Step 3: Create Virtual Environment

```powershell
python -m venv venv
```

### Step 4: Activate Virtual Environment

```powershell
# Run this command to activate:
.\venv\Scripts\Activate.ps1

# If you get an execution policy error, run this first:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
# Then try activating again:
.\venv\Scripts\Activate.ps1
```

**You should see `(venv)` at the start of your prompt when activated.**

### Step 5: Install Dependencies

```powershell
# Make sure (venv) is shown in your prompt
pip install -r requirements.txt
```

This will install all required packages including:
- FastAPI
- Uvicorn
- SQLAlchemy
- Alembic
- pytest
- All other dependencies

### Step 6: Create .env File

Create a file named `.env` in the project root with this content:

**For PostgreSQL (Production):**
```env
DATABASE_URL=postgresql://username:password@localhost:5432/issue_tracker
SECRET_KEY=your-secret-key-here-change-in-production
DEBUG=True
```

**For SQLite (Quick Start - No PostgreSQL needed):**
```env
DATABASE_URL=sqlite:///./issue_tracker.db
SECRET_KEY=dev-secret-key
DEBUG=True
```

### Step 7: Run Database Migrations

**For PostgreSQL:**
```powershell
# Make sure PostgreSQL is running and database exists
alembic upgrade head
```

**For SQLite:**
```powershell
# SQLite database will be created automatically
alembic upgrade head
```

### Step 8: Start the Application

```powershell
# Make sure virtual environment is activated (you see (venv))
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Or:
```powershell
python -m uvicorn app.main:app --reload
```

**The API will be available at:**
- Main API: http://localhost:8000
- Interactive Docs (Swagger): http://localhost:8000/docs
- Alternative Docs (ReDoc): http://localhost:8000/redoc

### Step 9: Test the API (Optional)

Open a new PowerShell window (keep server running):

```powershell
# Navigate to project
cd "D:\Task\Heaven Designs"

# Activate virtual environment
.\venv\Scripts\Activate.ps1

# Run tests
pytest

# Run tests with coverage
pytest --cov=app --cov-report=html
```

---

## Quick Command Reference

```powershell
# Activate virtual environment
.\venv\Scripts\Activate.ps1

# Install dependencies
pip install -r requirements.txt

# Run migrations
alembic upgrade head

# Start server
uvicorn app.main:app --reload

# Run tests
pytest

# Run specific test
pytest tests/test_issues.py

# Deactivate virtual environment (when done)
deactivate
```

---

## Troubleshooting

### "python is not recognized"
- Reinstall Python with "Add to PATH" checked
- Or restart terminal after installation
- Check PATH environment variable includes Python

### "Execution Policy" error when activating venv
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "pip is not recognized"
```powershell
python -m ensurepip --upgrade
```

### "ModuleNotFoundError" when running
- Make sure virtual environment is activated
- Reinstall dependencies: `pip install -r requirements.txt`

### "Database connection" error
- Check `.env` file exists and DATABASE_URL is correct
- For PostgreSQL: Ensure service is running
- For SQLite: Check file permissions

---

## Alternative: Use the Setup Script

I've created a `setup.ps1` script to automate setup. Once Python is working:

```powershell
# Run the setup script
.\setup.ps1
```

This will:
- Check Python installation
- Create virtual environment
- Install all dependencies
- Guide you through remaining steps

---

## Next Steps After Setup

1. ✅ Open http://localhost:8000/docs
2. ✅ Try the interactive API documentation
3. ✅ Create a test issue
4. ✅ Run tests: `pytest`
5. ✅ Read README.md for API usage examples

---

## Need Help?

Check these files for more information:
- `README.md` - Full API documentation
- `tests/README.md` - Test documentation
- `START_HERE.md` - Quick start guide

