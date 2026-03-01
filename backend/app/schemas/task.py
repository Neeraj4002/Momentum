"""
Task Schemas
"""
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime, date
from enum import Enum
from app.models.task import TaskStatus


class TimerAction(str, Enum):
    """Timer actions."""
    START = "start"
    PAUSE = "pause"
    STOP = "stop"
    RESUME = "resume"


class TaskCreate(BaseModel):
    """Schema for creating a task."""
    title: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    why_context: Optional[str] = None
    goal_id: Optional[int] = None
    scheduled_date: date
    estimated_minutes: Optional[int] = Field(None, ge=5, le=480)
    is_primary: bool = True


class TaskUpdate(BaseModel):
    """Schema for updating a task."""
    title: Optional[str] = Field(None, min_length=1, max_length=255)
    description: Optional[str] = None
    why_context: Optional[str] = None
    scheduled_date: Optional[date] = None
    estimated_minutes: Optional[int] = Field(None, ge=5, le=480)
    is_primary: Optional[bool] = None
    status: Optional[TaskStatus] = None  # Allow status changes (e.g., uncomplete)


class TaskResponse(BaseModel):
    """Schema for task response."""
    id: int
    user_id: int
    goal_id: Optional[int] = None
    title: str
    description: Optional[str] = None
    why_context: Optional[str] = None
    scheduled_date: date
    is_primary: bool
    estimated_minutes: Optional[int] = None
    actual_minutes: int
    status: TaskStatus
    is_completed: bool
    completed_at: Optional[datetime] = None
    timer_started_at: Optional[datetime] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    time_remaining_minutes: int = 0
    goal_title: Optional[str] = None  # Parent goal title for context

    class Config:
        from_attributes = True


class TaskListResponse(BaseModel):
    """Schema for list of tasks response."""
    tasks: List[TaskResponse]
    total: int


class TodayTaskResponse(BaseModel):
    """Schema for today's primary task."""
    task: Optional[TaskResponse] = None
    has_task: bool
    message: str = ""
    daily_commitment_minutes: Optional[int] = None


class TaskComplete(BaseModel):
    """Schema for completing a task."""
    partial: bool = False
    notes: Optional[str] = None


class TimerSessionResponse(BaseModel):
    """Schema for timer session."""
    id: int
    task_id: Optional[int] = None
    started_at: datetime
    ended_at: Optional[datetime] = None
    duration_minutes: Optional[int] = None
    was_completed: bool

    class Config:
        from_attributes = True
