# Issue Tracker API

A production-ready backend service for managing issues, comments, and labels. Built with **Python**, **FastAPI**, **PostgreSQL**, **SQLAlchemy**, and **Alembic**.

## Features

- ✅ **Issue CRUD** with optimistic concurrency control
- ✅ **Comments** management with validation
- ✅ **Labels** with atomic replacement operations
- ✅ **Bulk Status Updates** with transactional rollback
- ✅ **CSV Import** with validation and error reporting
- ✅ **Reports** for top assignees and resolution latency
- ✅ **Timeline** endpoint for issue history (bonus feature)

## Tech Stack

- **Python 3.10+**
- **FastAPI** - Modern, fast web framework
- **PostgreSQL** - Relational database
- **SQLAlchemy** - ORM for database operations
- **Alembic** - Database migrations
- **Pydantic** - Data validation
- **psycopg2** - PostgreSQL adapter

## Project Structure

```
.
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI application entry point
│   ├── config.py            # Application configuration
│   ├── database.py          # Database session management
│   ├── models.py            # SQLAlchemy database models
│   ├── schemas.py           # Pydantic schemas for validation
│   ├── routers/
│   │   ├── __init__.py
│   │   ├── issues.py        # Issue endpoints
│   │   ├── comments.py      # Comment endpoints
│   │   ├── labels.py        # Label endpoints
│   │   └── reports.py       # Report endpoints
│   └── services/
│       ├── __init__.py
│       ├── issue_service.py # Issue business logic
│       ├── csv_import.py    # CSV import service
│       └── timeline_service.py  # Timeline/history service
├── alembic/                 # Alembic migration files
│   ├── versions/
│   │   └── 001_initial_migration.py
│   ├── env.py
│   └── script.py.mako
├── alembic.ini              # Alembic configuration
├── requirements.txt         # Python dependencies
├── .env.example            # Environment variables template
└── README.md               # This file
```

## Setup Instructions

### Prerequisites

- Python 3.10 or higher
- PostgreSQL 12 or higher
- pip (Python package manager)

### Step 1: Clone and Navigate

```bash
cd "d:\Task\Heaven Designs"
```

### Step 2: Create Virtual Environment

```bash
python -m venv venv

# On Windows
venv\Scripts\activate

# On Linux/Mac
source venv/bin/activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 4: Configure Database

1. Create a PostgreSQL database:
   ```sql
   CREATE DATABASE issue_tracker;
   ```

2. Copy `.env.example` to `.env`:
   ```bash
   copy .env.example .env
   # On Linux/Mac: cp .env.example .env
   ```

3. Update `.env` with your database credentials:
   ```env
   DATABASE_URL=postgresql://username:password@localhost:5432/issue_tracker
   SECRET_KEY=your-secret-key-here
   DEBUG=True
   ```

### Step 5: Run Migrations

```bash
# Initialize database schema
alembic upgrade head
```

### Step 6: Run the Application

```bash
# Using uvicorn directly
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Or using Python
python -m app.main
```

The API will be available at: **http://localhost:8000**

API documentation (Swagger UI): **http://localhost:8000/docs**  
Alternative documentation (ReDoc): **http://localhost:8000/redoc**

## API Endpoints

### Issues

#### Create Issue
```http
POST /issues
Content-Type: application/json

{
  "title": "Fix login bug",
  "description": "Users cannot log in with special characters",
  "status": "open",
  "assignee_id": 1
}
```

**Response:**
```json
{
  "id": 1,
  "title": "Fix login bug",
  "description": "Users cannot log in with special characters",
  "status": "open",
  "assignee_id": 1,
  "version": 0,
  "created_at": "2024-01-01T12:00:00Z",
  "resolved_at": null,
  "assignee": {
    "id": 1,
    "name": "John Doe"
  },
  "labels": []
}
```

#### List Issues (with filters and pagination)
```http
GET /issues?page=1&page_size=10&status=open&assignee_id=1&title_search=bug
```

**Query Parameters:**
- `page` (int): Page number (default: 1)
- `page_size` (int): Items per page (1-100, default: 10)
- `status` (str, optional): Filter by status (open, in_progress, closed)
- `assignee_id` (int, optional): Filter by assignee ID
- `title_search` (str, optional): Partial match search in title

**Response:**
```json
{
  "total": 25,
  "page": 1,
  "page_size": 10,
  "pages": 3,
  "items": [...]
}
```

#### Get Issue by ID
```http
GET /issues/1
```

#### Update Issue (with optimistic locking)
```http
PATCH /issues/1
Content-Type: application/json

{
  "title": "Fix login bug - Updated",
  "status": "in_progress",
  "version": 0
}
```

**Note:** The `version` field is required for optimistic concurrency control. If the version doesn't match the current version, the update will fail with a 400 error.

#### Bulk Status Update
```http
POST /issues/bulk-status
Content-Type: application/json

{
  "issue_ids": [1, 2, 3],
  "status": "closed",
  "validate_assignment": true
}
```

**Response:**
```json
{
  "updated": 3,
  "failed": 0,
  "errors": []
}
```

#### CSV Import
```http
POST /issues/import
Content-Type: multipart/form-data

file: issues.csv
```

**CSV Format:**
```csv
title,description,status,assignee_id
"Issue 1","Description 1",open,1
"Issue 2","Description 2",in_progress,2
"Issue 3","Description 3",closed,1
```

**Response:**
```json
{
  "imported": 2,
  "failed": 1,
  "errors": ["Row 3: Assignee with id 2 not found"]
}
```

### Comments

#### Add Comment to Issue
```http
POST /issues/1/comments
Content-Type: application/json

{
  "issue_id": 1,
  "author_id": 1,
  "body": "This is a comment"
}
```

**Note:** The body cannot be empty. The author must exist in the database.

### Labels

#### Create Label
```http
POST /labels
Content-Type: application/json

{
  "name": "bug"
}
```

#### List All Labels
```http
GET /labels
```

#### Get Label by ID
```http
GET /labels/1
```

#### Replace Issue Labels (Atomic)
```http
PUT /issues/1/labels
Content-Type: application/json

[1, 2, 3]
```

**Note:** This operation is atomic - either all labels are replaced or none are. All provided label IDs must exist.

### Reports

#### Top Assignees
```http
GET /reports/top-assignees?limit=10
```

**Response:**
```json
{
  "top_assignees": [
    {
      "assignee_id": 1,
      "assignee_name": "John Doe",
      "issue_count": 15
    },
    {
      "assignee_id": 2,
      "assignee_name": "Jane Smith",
      "issue_count": 10
    }
  ]
}
```

#### Average Resolution Latency
```http
GET /reports/latency
```

**Response:**
```json
{
  "average_resolution_time_hours": 48.5,
  "average_resolution_time_days": 2.02,
  "resolved_count": 25,
  "total_issues": 50
}
```

### Timeline (Bonus Feature)

#### Get Issue Timeline
```http
GET /issues/1/timeline
```

**Response:**
```json
{
  "issue_id": 1,
  "timeline": [
    {
      "id": 1,
      "action": "created",
      "old_value": null,
      "new_value": "Issue 'Fix login bug' created",
      "user_id": 1,
      "user_name": "John Doe",
      "created_at": "2024-01-01T12:00:00Z"
    },
    {
      "id": 2,
      "action": "status_changed",
      "old_value": "open",
      "new_value": "in_progress",
      "user_id": 1,
      "user_name": "John Doe",
      "created_at": "2024-01-02T10:00:00Z"
    }
  ]
}
```

## Database Models

### Users
- `id` (Primary Key)
- `name` (Unique, Not Null)

### Issues
- `id` (Primary Key)
- `title` (Not Null)
- `description` (Nullable)
- `status` (Enum: open, in_progress, closed)
- `assignee_id` (Foreign Key → users.id)
- `version` (Integer, for optimistic locking)
- `created_at` (Timestamp)
- `resolved_at` (Timestamp, nullable)

### Comments
- `id` (Primary Key)
- `issue_id` (Foreign Key → issues.id)
- `author_id` (Foreign Key → users.id)
- `body` (Not Null, Not Empty)
- `created_at` (Timestamp)

### Labels
- `id` (Primary Key)
- `name` (Unique, Not Null)

### Issue Labels (Many-to-Many)
- `issue_id` (Foreign Key → issues.id)
- `label_id` (Foreign Key → labels.id)

### Issue History (Bonus)
- `id` (Primary Key)
- `issue_id` (Foreign Key → issues.id)
- `action` (String)
- `old_value` (Text, nullable)
- `new_value` (Text, nullable)
- `user_id` (Foreign Key → users.id, nullable)
- `created_at` (Timestamp)

## Key Features Explained

### Optimistic Concurrency Control

The issue update endpoint uses a `version` field to prevent concurrent modification conflicts:

1. Each issue has a `version` number (starts at 0)
2. When updating, you must provide the current version
3. If the version doesn't match, the update fails with a clear error message
4. On successful update, the version is incremented

**Example:**
```bash
# Get issue (version: 0)
GET /issues/1

# Try to update with wrong version
PATCH /issues/1
{
  "title": "New Title",
  "version": 0  # Wrong if another user updated it
}
# Response: 400 Bad Request - Version mismatch
```

### Transactional Operations

Both **bulk status updates** and **label replacement** use database transactions:

- If any validation fails, the entire operation is rolled back
- No partial updates occur - it's all or nothing
- Clear error messages indicate what went wrong

### CSV Import Validation

The CSV import feature:
- Validates each row individually
- Continues processing even if some rows fail
- Returns a summary with imported count, failed count, and detailed errors
- Validates that assignees exist before creating issues

## Development

### Running Migrations

```bash
# Create a new migration
alembic revision --autogenerate -m "Description"

# Apply migrations
alembic upgrade head

# Rollback one migration
alembic downgrade -1

# Rollback all migrations
alembic downgrade base
```

### Testing the API

You can use tools like:
- **Swagger UI**: http://localhost:8000/docs (interactive API documentation)
- **curl**: Command-line HTTP client
- **Postman**: API testing tool
- **HTTPie**: Modern command-line HTTP client

**Example with curl:**
```bash
# Create an issue
curl -X POST "http://localhost:8000/issues" \
  -H "Content-Type: application/json" \
  -d '{"title": "Test Issue", "status": "open"}'

# List issues
curl "http://localhost:8000/issues?page=1&page_size=10"
```

## Error Handling

The API returns standard HTTP status codes:
- `200 OK` - Success
- `201 Created` - Resource created successfully
- `400 Bad Request` - Invalid request data
- `404 Not Found` - Resource not found
- `409 Conflict` - Resource conflict (e.g., duplicate label name)
- `500 Internal Server Error` - Server error

Error responses include a `detail` field with a descriptive message:
```json
{
  "detail": "Issue with id 999 not found"
}
```

## Production Considerations

Before deploying to production:

1. **Security:**
   - Change `SECRET_KEY` in `.env`
   - Restrict CORS origins in `app/main.py`
   - Use environment-specific configuration
   - Implement authentication/authorization

2. **Database:**
   - Use connection pooling (configured in `database.py`)
   - Set up database backups
   - Monitor database performance

3. **Deployment:**
   - Use a production ASGI server (e.g., Gunicorn with Uvicorn workers)
   - Set up reverse proxy (Nginx)
   - Enable HTTPS/SSL
   - Configure logging

4. **Monitoring:**
   - Set up application monitoring
   - Log errors and performance metrics
   - Set up health check endpoints

## License

This project is provided as-is for educational and development purposes.

## Testing

The project includes comprehensive pytest test cases for all endpoints.

### Run Tests

```bash
# Run all tests
pytest

# Run with coverage report
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_issues.py

# Run with verbose output
pytest -v
```

### Test Coverage

- ✅ **Issue endpoints**: Create, list, get, update (with optimistic locking)
- ✅ **Comment endpoints**: Create with validation
- ✅ **Label endpoints**: Create, list, get, replace atomically
- ✅ **Bulk operations**: Status updates (transactional), CSV import
- ✅ **Reports**: Top assignees, latency calculation
- ✅ **Timeline**: Issue history tracking (bonus feature)

All tests use an in-memory SQLite database for fast, isolated execution. See `tests/README.md` for detailed test documentation.

## Support

For issues or questions, please refer to the FastAPI documentation:
- FastAPI: https://fastapi.tiangolo.com/
- SQLAlchemy: https://docs.sqlalchemy.org/
- Alembic: https://alembic.sqlalchemy.org/
- Pytest: https://docs.pytest.org/

