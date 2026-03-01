"""
Trajectory Backend - FastAPI Application
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.config import settings
from app.database import init_db
from app.api import auth, goals, tasks, progress, onboarding, notifications


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan handler for startup/shutdown events."""
    # Startup
    init_db()
    yield
    # Shutdown
    pass


# Create FastAPI application
app = FastAPI(
    title=settings.app_name,
    description="Backend API for Trajectory - Student Goal Achievement App",
    version=settings.api_version,
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# API prefix
API_PREFIX = f"/api/{settings.api_version}"

# Include routers
app.include_router(auth.router, prefix=f"{API_PREFIX}/auth", tags=["Authentication"])
app.include_router(onboarding.router, prefix=f"{API_PREFIX}/onboarding", tags=["Onboarding"])
app.include_router(goals.router, prefix=f"{API_PREFIX}/goals", tags=["Goals"])
app.include_router(tasks.router, prefix=f"{API_PREFIX}/tasks", tags=["Tasks"])
app.include_router(progress.router, prefix=f"{API_PREFIX}/progress", tags=["Progress"])
app.include_router(notifications.router, prefix=f"{API_PREFIX}/notifications", tags=["Notifications"])


@app.get("/", tags=["Health"])
async def root():
    """Root endpoint - health check."""
    return {
        "app": settings.app_name,
        "version": settings.api_version,
        "status": "healthy",
        "message": "Welcome to Trajectory API"
    }


@app.get("/health", tags=["Health"])
async def health_check():
    """Detailed health check endpoint."""
    return {
        "status": "healthy",
        "database": "connected",
        "version": settings.api_version
    }
