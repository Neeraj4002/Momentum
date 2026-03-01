"""
Progress Models - Streaks, Check-ins, Timer Sessions
"""
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey, Enum as SQLEnum, Date
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime, date
import enum

from app.database import Base


class CheckInResponse(str, enum.Enum):
    """Daily check-in responses."""
    YES = "yes"           # Full completion
    A_LITTLE = "a_little" # Partial completion
    NO = "no"             # No work done


class DailyCheckIn(Base):
    """
    Daily check-in record.
    
    End-of-day prompt: "Did you work on your goal today?"
    Used as backup when timer is skipped.
    """
    
    __tablename__ = "daily_checkins"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Check-in data
    check_in_date = Column(Date, nullable=False, index=True)
    response = Column(SQLEnum(CheckInResponse), nullable=False)
    notes = Column(Text, nullable=True)  # Optional reflection
    
    # Mood/Energy (optional, for future analytics)
    energy_level = Column(Integer, nullable=True)  # 1-5 scale
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    user = relationship("User", back_populates="check_ins")
    
    def __repr__(self):
        return f"<DailyCheckIn(date={self.check_in_date}, response={self.response})>"
    
    @property
    def counts_for_streak(self) -> bool:
        """Check if this check-in counts toward streak."""
        return self.response in [CheckInResponse.YES, CheckInResponse.A_LITTLE]


class Streak(Base):
    """
    Streak tracking for consistency.
    
    Tracks continuous days of progress.
    """
    
    __tablename__ = "streaks"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Current streak
    current_streak = Column(Integer, default=0)
    current_streak_start = Column(Date, nullable=True)
    
    # Best streak
    best_streak = Column(Integer, default=0)
    best_streak_start = Column(Date, nullable=True)
    best_streak_end = Column(Date, nullable=True)
    
    # Last activity
    last_active_date = Column(Date, nullable=True)
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    user = relationship("User", back_populates="streaks")
    
    def __repr__(self):
        return f"<Streak(user_id={self.user_id}, current={self.current_streak}, best={self.best_streak})>"
    
    def record_activity(self, activity_date: date = None):
        """Record activity for a date and update streak."""
        activity_date = activity_date or date.today()
        
        if self.last_active_date is None:
            # First activity ever
            self.current_streak = 1
            self.current_streak_start = activity_date
        elif activity_date == self.last_active_date:
            # Already recorded for today
            pass
        elif (activity_date - self.last_active_date).days == 1:
            # Consecutive day - extend streak
            self.current_streak += 1
        elif (activity_date - self.last_active_date).days > 1:
            # Streak broken - reset
            self.current_streak = 1
            self.current_streak_start = activity_date
        
        self.last_active_date = activity_date
        
        # Update best streak if needed
        if self.current_streak > self.best_streak:
            self.best_streak = self.current_streak
            self.best_streak_start = self.current_streak_start
            self.best_streak_end = activity_date
    
    def check_streak_broken(self) -> bool:
        """Check if streak is broken (no activity yesterday)."""
        if self.last_active_date is None:
            return False
        
        days_since_activity = (date.today() - self.last_active_date).days
        return days_since_activity > 1


class TimerSession(Base):
    """
    Timer session record.
    
    Tracks individual focus sessions for detailed analytics.
    """
    
    __tablename__ = "timer_sessions"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    task_id = Column(Integer, ForeignKey("tasks.id", ondelete="SET NULL"), nullable=True, index=True)
    
    # Session timing
    started_at = Column(DateTime(timezone=True), nullable=False)
    ended_at = Column(DateTime(timezone=True), nullable=True)
    duration_minutes = Column(Integer, nullable=True)
    
    # Session state
    was_completed = Column(Boolean, default=False)  # Did user complete without stopping early?
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    user = relationship("User", back_populates="timer_sessions")
    task = relationship("Task", back_populates="timer_sessions")
    
    def __repr__(self):
        return f"<TimerSession(id={self.id}, duration={self.duration_minutes}min)>"
    
    def end_session(self, completed: bool = True):
        """End the timer session."""
        self.ended_at = datetime.utcnow()
        self.was_completed = completed
        
        if self.started_at:
            elapsed = self.ended_at - self.started_at
            self.duration_minutes = int(elapsed.total_seconds() / 60)
