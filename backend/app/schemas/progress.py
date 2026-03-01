"""
Progress Schemas
"""
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime, date
from app.models.progress import CheckInResponse as CheckInResponseEnum


class CheckInCreate(BaseModel):
    """Schema for creating a daily check-in."""
    response: CheckInResponseEnum
    notes: Optional[str] = None
    energy_level: Optional[int] = Field(None, ge=1, le=5)
    check_in_date: Optional[date] = None  # Defaults to today


class CheckInResponse(BaseModel):
    """Schema for check-in response."""
    id: int
    user_id: int
    check_in_date: date
    response: CheckInResponseEnum
    notes: Optional[str] = None
    energy_level: Optional[int] = None
    created_at: datetime
    counts_for_streak: bool

    class Config:
        from_attributes = True


class StreakResponse(BaseModel):
    """Schema for streak information."""
    current_streak: int
    current_streak_start: Optional[date] = None
    best_streak: int
    best_streak_start: Optional[date] = None
    best_streak_end: Optional[date] = None
    last_active_date: Optional[date] = None
    is_streak_active: bool = False  # Whether streak is alive today


class ProgressStats(BaseModel):
    """Schema for overall progress statistics."""
    # Streak info
    current_streak: int
    best_streak: int
    
    # Task completion
    tasks_completed_today: int
    tasks_completed_this_week: int
    tasks_completed_this_month: int
    task_completion_rate: float  # Percentage
    
    # Time tracking
    total_minutes_today: int
    total_minutes_this_week: int
    total_minutes_this_month: int
    average_daily_minutes: float
    
    # Goals progress
    active_goals_count: int
    completed_goals_this_month: int
    
    # Consistency
    days_active_this_week: int
    days_active_this_month: int


class WeeklyReviewData(BaseModel):
    """Schema for weekly review."""
    week_start: date
    week_end: date
    tasks_planned: int
    tasks_completed: int
    total_minutes: int
    check_ins: List[CheckInResponse]
    goal_progress: List[dict]  # Goal title and progress


class DailyInsight(BaseModel):
    """Schema for daily insight/motivation."""
    message: str
    streak_status: str
    encouragement: str
