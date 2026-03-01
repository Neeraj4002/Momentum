"""
Task Model - Daily Tasks
"""
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey, Enum as SQLEnum, Date
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime, date
import enum

from app.database import Base


class TaskStatus(str, enum.Enum):
    """Task completion status."""
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SKIPPED = "skipped"
    PARTIAL = "partial"


class Task(Base):
    """
    Daily task model.
    
    Each day has ONE primary task derived from weekly goals.
    Tasks are the atomic unit of work in Trajectory.
    """
    
    __tablename__ = "tasks"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    goal_id = Column(Integer, ForeignKey("goals.id", ondelete="SET NULL"), nullable=True, index=True)
    
    # Task content
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    why_context = Column(Text, nullable=True)  # Connection to bigger goal
    
    # Scheduling
    scheduled_date = Column(Date, nullable=False, index=True)
    is_primary = Column(Boolean, default=True)  # Primary task for the day
    
    # Time tracking
    estimated_minutes = Column(Integer, nullable=True)  # User's daily commitment
    actual_minutes = Column(Integer, default=0)  # Time spent
    
    # Status
    status = Column(SQLEnum(TaskStatus), default=TaskStatus.PENDING, index=True)
    is_completed = Column(Boolean, default=False)
    completed_at = Column(DateTime(timezone=True), nullable=True)
    
    # Timer state
    timer_started_at = Column(DateTime(timezone=True), nullable=True)
    timer_paused_at = Column(DateTime(timezone=True), nullable=True)
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    user = relationship("User", back_populates="tasks")
    goal = relationship("Goal", back_populates="tasks")
    timer_sessions = relationship("TimerSession", back_populates="task", cascade="all, delete-orphan")
    
    def __repr__(self):
        return f"<Task(id={self.id}, date={self.scheduled_date}, title={self.title[:30]})>"
    
    def start_timer(self):
        """Start the task timer."""
        self.timer_started_at = datetime.utcnow()
        self.status = TaskStatus.IN_PROGRESS
    
    def stop_timer(self):
        """Stop the timer and calculate time spent."""
        if self.timer_started_at:
            elapsed = datetime.utcnow() - self.timer_started_at
            self.actual_minutes += int(elapsed.total_seconds() / 60)
            self.timer_started_at = None
    
    def complete(self, partial: bool = False):
        """Mark task as completed."""
        self.stop_timer()
        self.is_completed = True
        self.status = TaskStatus.PARTIAL if partial else TaskStatus.COMPLETED
        self.completed_at = datetime.utcnow()
    
    def skip(self):
        """Skip the task."""
        self.status = TaskStatus.SKIPPED
        self.timer_started_at = None
    
    @property
    def is_today(self) -> bool:
        """Check if task is for today."""
        return self.scheduled_date == date.today()
    
    @property
    def time_remaining_minutes(self) -> int:
        """Calculate remaining time for the task."""
        if not self.estimated_minutes:
            return 0
        remaining = self.estimated_minutes - self.actual_minutes
        return max(0, remaining)
