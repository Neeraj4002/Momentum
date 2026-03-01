"""
Goal Schemas
"""
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from app.models.goal import GoalType, LifeArea


class GoalCreate(BaseModel):
    """Schema for creating a goal."""
    goal_type: GoalType
    title: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    life_area: Optional[LifeArea] = None
    parent_id: Optional[int] = None
    year: Optional[int] = Field(None, ge=2020, le=2100)
    month: Optional[int] = Field(None, ge=1, le=12)
    week: Optional[int] = Field(None, ge=1, le=53)
    display_order: int = 0


class GoalUpdate(BaseModel):
    """Schema for updating a goal."""
    title: Optional[str] = Field(None, min_length=1, max_length=255)
    description: Optional[str] = None
    life_area: Optional[LifeArea] = None
    is_active: Optional[bool] = None
    is_completed: Optional[bool] = None
    display_order: Optional[int] = None


class GoalResponse(BaseModel):
    """Schema for goal response."""
    id: int
    user_id: int
    goal_type: GoalType
    parent_id: Optional[int] = None
    title: str
    description: Optional[str] = None
    life_area: Optional[LifeArea] = None
    year: Optional[int] = None
    month: Optional[int] = None
    week: Optional[int] = None
    is_active: bool
    is_completed: bool
    completed_at: Optional[datetime] = None
    display_order: int
    created_at: datetime
    updated_at: Optional[datetime] = None
    progress_percentage: float = 0.0
    children_count: int = 0

    class Config:
        from_attributes = True


class GoalListResponse(BaseModel):
    """Schema for list of goals response."""
    goals: List[GoalResponse]
    total: int


class GoalHierarchy(BaseModel):
    """Schema for goal with its children."""
    id: int
    goal_type: GoalType
    title: str
    description: Optional[str] = None
    life_area: Optional[LifeArea] = None
    is_completed: bool
    progress_percentage: float = 0.0
    children: List["GoalHierarchy"] = []

    class Config:
        from_attributes = True


# Enable forward reference
GoalHierarchy.model_rebuild()
