# How the Issue Tracker API Works

## 🏗️ Architecture Overview

The Issue Tracker API is built using a **layered architecture** with clear separation of concerns:

```
┌─────────────────────────────────────────┐
│   FastAPI Application (app/main.py)     │
│   - Routes all HTTP requests            │
│   - Handles HTTP status codes           │
│   - Provides Swagger documentation      │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│   Routers (app/routers/)                │
│   - issues.py: Issue endpoints          │
│   - comments.py: Comment endpoints      │
│   - labels.py: Label endpoints          │
│   - reports.py: Report endpoints        │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│   Service Layer (app/services/)         │
│   - issue_service.py: Business logic    │
│   - csv_import.py: CSV processing       │
│   - timeline_service.py: History tracking│
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│   Database Layer (app/database.py)      │
│   - SQLAlchemy ORM                      │
│   - Session management                  │
│   - Connection pooling                  │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│   Database (PostgreSQL/SQLite)          │
│   - Tables: users, issues, comments,    │
│            labels, issue_labels,        │
│            issue_history                │
└─────────────────────────────────────────┘
```

---

## 📊 Database Schema

### Tables and Relationships

```
users
├── id (Primary Key)
├── name (Unique, Not Null)
│
├──► assigned_issues (One-to-Many with issues)
└──► comments (One-to-Many with comments)

issues
├── id (Primary Key)
├── title (Not Null)
├── description
├── status (Enum: open, in_progress, closed)
├── assignee_id (Foreign Key → users.id)
├── version (Optimistic Locking)
├── created_at
├── resolved_at
│
├──► assignee (Many-to-One with users)
├──► comments (One-to-Many with comments)
├──► labels (Many-to-Many via issue_labels)
└──► history (One-to-Many with issue_history)

comments
├── id (Primary Key)
├── issue_id (Foreign Key → issues.id)
├── author_id (Foreign Key → users.id)
├── body (Not Null, Not Empty)
└── created_at

labels
├── id (Primary Key)
└── name (Unique, Not Null)

issue_labels (Junction Table - Many-to-Many)
├── issue_id (Foreign Key → issues.id)
└── label_id (Foreign Key → labels.id)

issue_history (Bonus Feature - Timeline)
├── id (Primary Key)
├── issue_id (Foreign Key → issues.id)
├── action (String)
├── old_value
├── new_value
├── user_id (Foreign Key → users.id)
└── created_at
```

---

## 🔄 Request Flow Example

### Example: Creating an Issue

```
1. Client sends POST request
   POST /issues
   {
     "title": "Fix login bug",
     "description": "Users cannot log in",
     "status": "open",
     "assignee_id": 1
   }
   
   ↓

2. FastAPI receives request
   - Validates JSON format
   - Matches route to POST /issues in issues.py router
   
   ↓

3. Router validates input (Pydantic Schema)
   - Checks title is not empty
   - Validates status enum value
   - Verifies assignee_id if provided
   
   ↓

4. Router calls Service Layer
   - IssueService.create_issue()
   - Service validates assignee exists
   - Service creates Issue object
   
   ↓

5. Service interacts with Database
   - Creates new Issue record
   - Sets version = 0 (optimistic locking)
   - Sets created_at timestamp
   - Commits transaction
   
   ↓

6. Service creates History entry
   - Logs "created" action in issue_history
   - Records user_id if provided
   
   ↓

7. Response sent back
   201 Created
   {
     "id": 1,
     "title": "Fix login bug",
     "status": "open",
     "version": 0,
     "assignee_id": 1,
     "created_at": "2024-01-01T12:00:00Z"
   }
```

---

## 🔑 Key Features Explained

### 1. Optimistic Concurrency Control (Version Locking)

**Problem**: Multiple users updating the same issue simultaneously could overwrite each other's changes.

**Solution**: Version-based optimistic locking.

**How it works:**

```python
# User A gets issue (version: 0)
GET /issues/1
{
  "id": 1,
  "title": "Fix bug",
  "version": 0
}

# User A updates issue with current version
PATCH /issues/1
{
  "title": "Fix critical bug",
  "version": 0  # ✅ Correct version
}
# Success! Version incremented to 1

# User B also has version 0, tries to update
PATCH /issues/1
{
  "title": "Fix minor bug",
  "version": 0  # ❌ Wrong! Current version is 1
}
# Error: "Version mismatch. Current version: 1, provided: 0"
```

**Implementation:**
- Each issue has a `version` field (integer, starts at 0)
- On every update, version is checked
- If versions match: Update succeeds, version incremented
- If versions don't match: Update fails with error message

---

### 2. Transactional Operations

**Bulk Status Update** ensures all-or-nothing behavior:

```python
POST /issues/bulk-status
{
  "issue_ids": [1, 2, 3],
  "status": "closed",
  "validate_assignment": true
}
```

**Flow:**
1. Start database transaction
2. Validate all issues exist
3. Check assignees (if validate_assignment = true)
4. Update all issues if validations pass
5. Create history entries for each update
6. **Commit transaction** (all succeed) OR **Rollback** (if any fails)

**Result:**
- ✅ All updates succeed together, OR
- ❌ All updates are rolled back if any validation fails
- No partial updates possible

**Label Replacement** uses the same pattern:
```python
PUT /issues/1/labels
[1, 2, 3]  # Replace all labels with these IDs

# Transaction:
# 1. Delete all existing labels for issue
# 2. Add new labels
# 3. Commit (all succeed) or Rollback (if any label invalid)
```

---

### 3. CSV Import with Validation

**How CSV import works:**

```python
POST /issues/import
Content-Type: multipart/form-data
file: issues.csv
```

**Process:**
1. **Parse CSV file** row by row
2. **Validate each row:**
   - Title required (non-empty)
   - Status must be valid enum (defaults to "open" if invalid)
   - Assignee ID must exist (if provided)
3. **Create issues one by one:**
   - Each row creates an Issue object
   - Validates assignee exists
   - Sets default values for missing fields
4. **Track errors:**
   - Continue processing even if some rows fail
   - Collect error messages per row
5. **Return summary:**
   ```json
   {
     "imported": 10,
     "failed": 2,
     "errors": [
       "Row 5: Title is required",
       "Row 8: Assignee with id 99 not found"
     ]
   }
   ```

**Sample CSV:**
```csv
title,description,status,assignee_id
"Bug Fix","Fix critical bug",open,1
"New Feature","Add search",in_progress,2
"Invalid Row",,closed,999  # This will fail - assignee doesn't exist
```

---

### 4. History Tracking (Timeline Feature)

**Automatic history creation** for every change:

**What gets tracked:**
- ✅ Issue creation
- ✅ Status changes
- ✅ Title changes
- ✅ Description changes
- ✅ Assignee changes
- ✅ Comment additions
- ✅ Label replacements

**Example timeline:**
```json
GET /issues/1/timeline

{
  "issue_id": 1,
  "timeline": [
    {
      "action": "created",
      "old_value": null,
      "new_value": "Issue 'Fix bug' created",
      "user_id": 1,
      "created_at": "2024-01-01T10:00:00Z"
    },
    {
      "action": "status_changed",
      "old_value": "open",
      "new_value": "in_progress",
      "user_id": 1,
      "created_at": "2024-01-01T11:00:00Z"
    },
    {
      "action": "comment_added",
      "old_value": null,
      "new_value": "Comment added by John Doe",
      "user_id": 1,
      "created_at": "2024-01-01T12:00:00Z"
    }
  ]
}
```

**Implementation:**
- Service layer automatically calls `_create_history_entry()` on every change
- History entries include: action type, old value, new value, user who made change, timestamp
- Ordered by creation time (newest first)

---

### 5. Pagination and Filtering

**List issues with filters:**
```python
GET /issues?page=1&page_size=10&status=open&assignee_id=1&title_search=bug
```

**How it works:**
1. **Parse query parameters:**
   - `page`: Page number (default: 1)
   - `page_size`: Items per page (default: 10, max: 100)
   - `status`: Filter by status (open/in_progress/closed)
   - `assignee_id`: Filter by assignee
   - `title_search`: Partial match search in title (case-insensitive)

2. **Build SQL query:**
   ```sql
   SELECT * FROM issues
   WHERE status = 'open'
     AND assignee_id = 1
     AND title ILIKE '%bug%'
   ORDER BY created_at DESC
   LIMIT 10 OFFSET 0
   ```

3. **Calculate pagination:**
   - Total count of matching issues
   - Total pages = ceil(total / page_size)
   - Current page items

4. **Return response:**
   ```json
   {
     "total": 25,
     "page": 1,
     "page_size": 10,
     "pages": 3,
     "items": [...]
   }
   ```

---

### 6. Reports

#### Top Assignees Report

**Query:**
```python
GET /reports/top-assignees?limit=10
```

**How it works:**
1. **SQL Query:**
   ```sql
   SELECT 
     users.id,
     users.name,
     COUNT(issues.id) as issue_count
   FROM users
   LEFT JOIN issues ON users.id = issues.assignee_id
   GROUP BY users.id, users.name
   ORDER BY issue_count DESC
   LIMIT 10
   ```

2. **Result:**
   ```json
   {
     "top_assignees": [
       {"assignee_id": 1, "assignee_name": "John", "issue_count": 15},
       {"assignee_id": 2, "assignee_name": "Jane", "issue_count": 10}
     ]
   }
   ```

#### Latency Report (Average Resolution Time)

**Query:**
```python
GET /reports/latency
```

**How it works:**
1. **Filter resolved issues:**
   ```sql
   SELECT * FROM issues
   WHERE status = 'closed'
     AND resolved_at IS NOT NULL
     AND created_at IS NOT NULL
   ```

2. **Calculate time differences:**
   ```python
   for issue in resolved_issues:
       time_diff = issue.resolved_at - issue.created_at
       total_seconds += time_diff.total_seconds()
   ```

3. **Calculate averages:**
   - Average hours = total_seconds / count / 3600
   - Average days = average_hours / 24

4. **Result:**
   ```json
   {
     "average_resolution_time_hours": 48.5,
     "average_resolution_time_days": 2.02,
     "resolved_count": 25,
     "total_issues": 50
   }
   ```

---

## 🔐 Data Validation

### Input Validation (Pydantic Schemas)

**Request validation happens automatically:**

```python
# IssueCreate schema
{
  "title": str (required, min_length=1, max_length=500),
  "description": str (optional),
  "status": enum (open/in_progress/closed, default=open),
  "assignee_id": int (optional)
}

# CommentCreate schema
{
  "body": str (required, min_length=1, not empty after strip),
  "issue_id": int (required),
  "author_id": int (required)
}
```

**What happens:**
1. FastAPI receives request
2. Pydantic validates against schema
3. If invalid: Returns 422 Unprocessable Entity with error details
4. If valid: Proceeds to business logic

**Example validation errors:**
```json
// Empty title
{
  "detail": [
    {
      "loc": ["body", "title"],
      "msg": "String should have at least 1 character",
      "type": "string_too_short"
    }
  ]
}

// Invalid status
{
  "detail": [
    {
      "loc": ["body", "status"],
      "msg": "Input should be 'open', 'in_progress' or 'closed'"
    }
  ]
}
```

---

## 📝 Complete Example: Full Workflow

### Scenario: Creating and managing an issue

**Step 1: Create User**
```bash
# (Users would typically be created via admin interface)
# But for this example, we'll assume user exists
```

**Step 2: Create Issue**
```bash
POST /issues
{
  "title": "Add user authentication",
  "description": "Implement JWT-based auth",
  "status": "open",
  "assignee_id": 1
}

Response: 201 Created
{
  "id": 1,
  "title": "Add user authentication",
  "status": "open",
  "version": 0,
  "assignee_id": 1,
  "created_at": "2024-01-01T10:00:00Z"
}
```

**Step 3: Add Comment**
```bash
POST /issues/1/comments
{
  "issue_id": 1,
  "author_id": 1,
  "body": "Starting work on this issue"
}

Response: 201 Created
{
  "id": 1,
  "issue_id": 1,
  "author_id": 1,
  "body": "Starting work on this issue",
  "created_at": "2024-01-01T10:05:00Z"
}
```

**Step 4: Update Status (with version)**
```bash
PATCH /issues/1
{
  "status": "in_progress",
  "version": 0  # Must match current version
}

Response: 200 OK
{
  "id": 1,
  "status": "in_progress",
  "version": 1,  # Incremented
  ...
}
```

**Step 5: Add Labels**
```bash
# First create labels
POST /labels {"name": "backend"}
POST /labels {"name": "high-priority"}

# Then assign to issue (atomic replacement)
PUT /issues/1/labels
[1, 2]  # Label IDs

Response: 200 OK
{
  "issue_id": 1,
  "labels": [
    {"id": 1, "name": "backend"},
    {"id": 2, "name": "high-priority"}
  ]
}
```

**Step 6: Check Timeline**
```bash
GET /issues/1/timeline

Response: 200 OK
{
  "issue_id": 1,
  "timeline": [
    {"action": "created", ...},
    {"action": "comment_added", ...},
    {"action": "status_changed", "old_value": "open", "new_value": "in_progress", ...},
    {"action": "labels_replaced", ...}
  ]
}
```

**Step 7: Close Issue**
```bash
PATCH /issues/1
{
  "status": "closed",
  "version": 1  # Must match current version
}

Response: 200 OK
{
  "id": 1,
  "status": "closed",
  "version": 2,
  "resolved_at": "2024-01-01T15:00:00Z",  # Automatically set
  ...
}
```

---

## 🔍 Error Handling

### HTTP Status Codes

- **200 OK**: Successful GET, PATCH, PUT requests
- **201 Created**: Successful POST requests (create operations)
- **400 Bad Request**: Validation errors, version mismatch, invalid data
- **404 Not Found**: Resource doesn't exist (issue, user, label)
- **409 Conflict**: Duplicate resource (label name already exists)
- **422 Unprocessable Entity**: Schema validation errors (missing required fields, wrong types)
- **500 Internal Server Error**: Unexpected server errors

### Error Response Format

```json
{
  "detail": "Error message describing what went wrong"
}
```

**Examples:**
```json
// Version mismatch
{
  "detail": "Version mismatch. Current version: 1, provided version: 0. Please refresh and try again."
}

// Resource not found
{
  "detail": "Issue with id 999 not found"
}

// Validation error
{
  "detail": [
    {
      "loc": ["body", "title"],
      "msg": "String should have at least 1 character"
    }
  ]
}
```

---

## 🚀 Performance Considerations

### Database Indexes

Optimized with indexes on frequently queried fields:
- `users.name` (unique index)
- `issues.title` (for search)
- `issues.status` (for filtering)
- `issues.assignee_id` (for filtering)
- `issues.created_at` (for sorting)
- `comments.issue_id` (for loading comments)
- `labels.name` (unique index)

### Connection Pooling

SQLAlchemy uses connection pooling:
- Pool size: 10 connections
- Max overflow: 20 connections
- Pre-ping: Checks connections before use

### Query Optimization

- Eager loading for relationships (using SQLAlchemy relationships)
- Pagination limits result set size
- Filtering happens at database level (not in application)

---

## 📚 API Documentation

The API includes **automatic interactive documentation**:

- **Swagger UI**: http://localhost:8000/docs
  - Try endpoints directly in browser
  - See request/response schemas
  - Test with real data

- **ReDoc**: http://localhost:8000/redoc
  - Clean, readable documentation
  - Grouped by tags
  - Search functionality

---

## 🧪 Testing

All functionality is covered by pytest tests:

- **Test isolation**: Each test uses a fresh database
- **Fixtures**: Reusable test data (users, issues, labels)
- **Coverage**: All endpoints and edge cases tested
- **Run tests**: `py -m pytest`

See `tests/README.md` for detailed test documentation.

---

## 📖 Summary

The Issue Tracker API is a **production-ready, well-architected** system with:

✅ **Clean Architecture**: Separated layers (routes, services, database)  
✅ **Optimistic Locking**: Prevents concurrent modification conflicts  
✅ **Transactional Operations**: Ensures data consistency  
✅ **Comprehensive Validation**: Input validation at multiple levels  
✅ **History Tracking**: Complete audit trail of changes  
✅ **Flexible Filtering**: Powerful query capabilities  
✅ **Rich Reports**: Business intelligence features  
✅ **CSV Import**: Bulk data processing  
✅ **Full Documentation**: Auto-generated API docs  
✅ **Test Coverage**: Comprehensive test suite  

The system is designed to handle real-world challenges like concurrency, transactions, validation, and scalability!
