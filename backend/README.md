# Trajectory Backend

FastAPI backend for the Trajectory student goal achievement app.

## Setup

### 1. Create Virtual Environment
```bash
python -m venv venv
source venv/bin/activate  # Linux/Mac
venv\Scripts\activate     # Windows
```

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

### 3. Configure Environment
```bash
cp .env.example .env
# Edit .env with your database credentials and secret key
```

### 4. Setup Database
```bash
# Create PostgreSQL database named 'trajectory'
# Run migrations
alembic upgrade head
```

### 5. Run Development Server
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## API Documentation

Once running, visit:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Project Structure

```
app/
├── main.py          # FastAPI application entry point
├── config.py        # Configuration settings
├── database.py      # Database connection
├── models/          # SQLAlchemy ORM models
├── schemas/         # Pydantic request/response schemas
├── api/             # API route handlers
├── services/        # Business logic layer
└── utils/           # Helper functions and dependencies
```

## API Endpoints

### Authentication
- `POST /api/v1/auth/register` - User registration
- `POST /api/v1/auth/login` - User login
- `POST /api/v1/auth/refresh` - Refresh access token
- `GET /api/v1/auth/me` - Get current user

### Onboarding
- `POST /api/v1/onboarding/complete` - Complete onboarding flow
- `GET /api/v1/onboarding/status` - Get onboarding status

### Goals
- `GET /api/v1/goals/` - List all goals
- `POST /api/v1/goals/` - Create a goal
- `GET /api/v1/goals/{id}` - Get goal details
- `PUT /api/v1/goals/{id}` - Update goal
- `DELETE /api/v1/goals/{id}` - Delete goal

### Tasks
- `GET /api/v1/tasks/today` - Get today's task
- `GET /api/v1/tasks/` - List tasks
- `POST /api/v1/tasks/` - Create task
- `PUT /api/v1/tasks/{id}` - Update task
- `POST /api/v1/tasks/{id}/start` - Start timer
- `POST /api/v1/tasks/{id}/complete` - Complete task

### Progress
- `GET /api/v1/progress/streak` - Get current streak
- `POST /api/v1/progress/checkin` - Daily check-in
- `GET /api/v1/progress/stats` - Get progress statistics
