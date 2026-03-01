# Momentum 🚀

> **Direction over time** — A student productivity and goal planning app designed to help you build sustainable habits and achieve your academic goals.

Momentum is a cross-platform mobile app that combines daily task management with long-term goal tracking. Built with a focus on student workflows, it helps you break down ambitious goals into actionable tasks and maintain consistent progress through intelligent reminders and streak tracking.

## ✨ Features

- **Goal Hierarchy** - Define yearly goals, break them into quarterly milestones, then weekly objectives
- **Weekly Task Planning** - Plan and schedule tasks across the week with intelligent date handling
- **Daily Focus** - Start a focused work session with built-in timer and distraction tracking
- **Progress Tracking** - Visual progress indicators for goals and completion analytics
- **Streak System** - Maintain motivation with current and best streak tracking
- **Smart Notifications** - Personalized reminders at your preferred times
- **Task Management** - Create, edit, complete, and uncomplete tasks with full history
- **Cross-Platform** - iOS, Android, macOS, Windows, Linux, and Web support

## 🛠 Tech Stack

### Frontend
- **Flutter/Dart** - Cross-platform mobile development
- **Riverpod** - State management with reactive programming
- **go_router** - Type-safe routing and navigation
- **Google Fonts** - Beautiful typography
- **Phosphor Icons** - Elegant icon library

### Backend
- **FastAPI** - High-performance Python web framework
- **SQLAlchemy** - ORM for database operations
- **PostgreSQL** - Robust relational database
- **Alembic** - Database migrations
- **Docker** - Containerized deployment

### Design
- **Thoughtful Clarity Design System** - Consistent, accessible UI patterns
- **Custom Theme** - Forest green, warm indigo, and neutral color palette
- **Material Design 3** - Modern design principles

## 📁 Project Structure

```
Momentum/
├── frontend/                  # Flutter mobile/web app
│   ├── lib/
│   │   ├── core/             # Design system, routing, theme
│   │   ├── features/         # Feature-specific screens & logic
│   │   ├── models/           # Data models
│   │   ├── providers/        # Riverpod state management
│   │   ├── services/         # API & business logic
│   │   └── main.dart
│   ├── test/                 # Widget tests
│   └── pubspec.yaml
│
├── backend/                   # FastAPI server
│   ├── app/
│   │   ├── api/              # API route handlers
│   │   ├── models/           # SQLAlchemy models
│   │   ├── schemas/          # Pydantic validation schemas
│   │   ├── services/         # Business logic
│   │   ├── utils/            # Helpers & utilities
│   │   └── main.py
│   ├── alembic/              # Database migrations
│   ├── tests/                # Unit tests
│   ├── requirements.txt
│   └── docker-compose.yml
│
├── .github/
│   ├── instructions/         # Development guidelines
│   └── skills/               # Domain expertise documentation
│
└── README.md
```

## 🚀 Getting Started

### Prerequisites

**Frontend:**
- Flutter 3.24+ (supports Dart 3.5+)
- iOS 12.0+ / Android 7.0+

**Backend:**
- Python 3.11+
- PostgreSQL 12+
- Docker & Docker Compose (optional)

### Installation

#### 1️⃣ Backend Setup

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Create .env file
cp .env.example .env

# Set up PostgreSQL (using Docker)
docker-compose up -d

# Run migrations
alembic upgrade head

# Start the server
uvicorn app.main:app --reload
```

Backend will run at `http://localhost:8000`

#### 2️⃣ Frontend Setup

```bash
cd front

# Get dependencies
flutter pub get

# Run on preferred device
flutter run -d chrome          # Web
flutter run -d ios             # iOS simulator
flutter run -d android-chrome  # Android emulator
```

## 📱 Usage

### Define Your Goals
1. Open the Goals tab
2. Create a yearly goal (e.g., "Improve GPA to 3.8")
3. Set quarterly milestones within each goal
4. Break down into weekly objectives

### Plan Your Week
1. Go to Tasks tab
2. Create tasks for the week
3. Assign to specific days and goals
4. Set duration estimates and priority

### Daily Focus
1. View "Today's Focus" on home screen
2. Tap any task to see details
3. Hit "Start Focus" to begin a timed session
4. Stay focused and complete the task

### Track Progress
1. Mark tasks/goals as complete
2. View your current streak
3. Check progress charts
4. Receive motivational notifications

## 🏗 Architecture

### State Management (Riverpod)
- `authStateProvider` - User authentication & profile
- `goalsProvider` - Goal CRUD operations
- `tasksProvider` - Task management
- `streakProvider` - Streak tracking
- `progressProvider` - Analytics & metrics

### API Endpoints
```
POST   /api/auth/register       - Create account
POST   /api/auth/login          - Authenticate
GET    /api/goals               - List user's goals
POST   /api/goals               - Create goal
PUT    /api/goals/{id}          - Update goal
GET    /api/tasks               - List tasks for week
POST   /api/tasks               - Create task
PUT    /api/tasks/{id}          - Update task
DELETE /api/tasks/{id}          - Delete task
POST   /api/progress/complete   - Mark task complete
```

### Database Schema
- **users** - User accounts & preferences
- **goals** - Goal definitions with hierarchy
- **tasks** - Weekly tasks linked to goals
- **progress** - Task completion history
- **notifications** - Notification history & settings

## 🎨 Design System

### Colors
- **Accent**: Forest Green (#2D6A4F)
- **Secondary**: Warm Indigo (#5B5EA6)
- **Neutral**: Grays for backgrounds & text

### Typography
- **Display**: Lobster (branding)
- **Headings**: System font, bold weights
- **Body**: System font, regular weight
- **Code**: Monospace

### Spacing
- **Base**: 8pt grid system
- **Components**: 16pt, 24pt, 32pt padding

## 📊 Database Migrations

```bash
# Create new migration
alembic revision --autogenerate -m "Add new_field to tasks table"

# Apply migrations
alembic upgrade head

# Rollback
alembic downgrade -1
```

## ✅ Testing

### Frontend
```bash
cd front
flutter test
```

### Backend
```bash
cd backend
pytest
pytest --cov=app          # With coverage
```

## 🔐 Security

- JWT token authentication
- Password hashing with bcrypt
- CORS enabled for authorized domains
- Rate limiting on API endpoints
- Input validation via Pydantic

## 📝 Development Guidelines

Refer to `.github/instructions/copilot-instructions.md` for development conventions and best practices.

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Create a feature branch (`git checkout -b feature/AmazingFeature`)
2. Commit changes (`git commit -m 'Add some AmazingFeature'`)
3. Push to branch (`git push origin feature/AmazingFeature`)
4. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋 Support

For questions or issues, feel free to open an issue on GitHub or reach out to the development team.

---

**Built with ❤️ to help students build momentum toward their goals.**
