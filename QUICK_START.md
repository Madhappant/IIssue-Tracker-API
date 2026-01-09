# ✅ Quick Start - Server Ready!

## Installation Complete! ✅

All dependencies have been installed successfully!

## Next Steps:

### 1. Start the Server

The server should already be starting in the background. To start it manually, run:

```powershell
cd "D:\Task\Heaven Designs"
py -m uvicorn app.main:app --reload
```

**Note**: Use `py -m uvicorn` instead of just `uvicorn` since Python Scripts directory may not be in PATH.

### 2. Access the API

Once the server is running, open your browser and go to:

- **Interactive API Documentation (Swagger UI)**: http://localhost:8000/docs
- **Alternative Documentation (ReDoc)**: http://localhost:8000/redoc
- **Health Check**: http://localhost:8000/health
- **API Root**: http://localhost:8000/

### 3. Test the API

You can test the API using:
- The interactive documentation at `/docs`
- curl commands
- Postman
- Or the provided pytest tests

### 4. Run Tests (Optional)

Open a **NEW PowerShell window** and run:

```powershell
cd "D:\Task\Heaven Designs"
py -m pytest
```

Or with coverage:
```powershell
py -m pytest --cov=app --cov-report=html
```

## Configuration

### Database

A `.env` file has been created with SQLite configuration:
- **Database**: `issue_tracker.db` (SQLite file)
- **Location**: `D:\Task\Heaven Designs\issue_tracker.db`

### For PostgreSQL (Production)

If you want to use PostgreSQL instead, edit the `.env` file:

```env
DATABASE_URL=postgresql://username:password@localhost:5432/issue_tracker
SECRET_KEY=your-secret-key-here
DEBUG=True
```

Then install PostgreSQL adapter:
```powershell
py -m pip install psycopg[binary]
```

And run migrations:
```powershell
py -m alembic upgrade head
```

## Important Notes

### Python Commands

Since Python Scripts may not be in PATH, use:
- `py -m pip` instead of `pip`
- `py -m uvicorn` instead of `uvicorn`
- `py -m pytest` instead of `pytest`
- `py -m alembic` instead of `alembic`

### Virtual Environment (Optional but Recommended)

If you want to use a virtual environment (recommended):

```powershell
# Create virtual environment
py -m venv venv

# Activate it
.\venv\Scripts\Activate.ps1

# Install dependencies (if not already done)
pip install -r requirements.txt

# Run server
uvicorn app.main:app --reload
```

### Server Commands

**Start server:**
```powershell
py -m uvicorn app.main:app --reload
```

**Stop server:**
Press `Ctrl+C` in the terminal where server is running

**Server options:**
- `--reload` - Auto-reload on code changes (development)
- `--host 0.0.0.0` - Make accessible from other devices
- `--port 8000` - Change port (default: 8000)

## Troubleshooting

### "ModuleNotFoundError"
- Make sure dependencies are installed: `py -m pip install -r requirements.txt`
- If using venv, make sure it's activated

### "Port already in use"
- Change port: `py -m uvicorn app.main:app --reload --port 8001`
- Or stop the existing process on port 8000

### "Database connection error"
- Check `.env` file exists and has correct DATABASE_URL
- For SQLite: Database file will be created automatically
- For PostgreSQL: Ensure PostgreSQL is running and database exists

### "Alembic migration errors"
- Check DATABASE_URL in `.env` file
- Run: `py -m alembic upgrade head`

## API Endpoints Quick Reference

- `POST /issues` - Create issue
- `GET /issues` - List issues (with filters & pagination)
- `GET /issues/{id}` - Get issue by ID
- `PATCH /issues/{id}` - Update issue (with optimistic locking)
- `POST /issues/{id}/comments` - Add comment
- `PUT /issues/{id}/labels` - Replace labels
- `POST /issues/bulk-status` - Bulk status update
- `POST /issues/import` - Import from CSV
- `GET /reports/top-assignees` - Top assignees report
- `GET /reports/latency` - Average resolution latency
- `GET /issues/{id}/timeline` - Issue timeline (bonus)

See `README.md` for full API documentation and examples.

## Success! 🎉

Your Issue Tracker API is now ready to use!

Open http://localhost:8000/docs in your browser to explore the interactive API documentation.
