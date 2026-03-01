"""
Onboarding Schemas
"""
from pydantic import BaseModel, Field
from typing import Optional, List
from app.models.goal import LifeArea


class OnboardingData(BaseModel):
    """Schema for completing onboarding."""
    
    # Screen 2: Time Horizon
    time_horizon_years: int = Field(..., ge=5, le=10)
    
    # Screen 3: Life Direction
    life_areas: List[LifeArea] = Field(..., min_length=1, max_length=6)
    
    # Screen 4: Outcome Definition (long-term goals)
    long_term_goals: List[dict] = Field(
        ...,
        description="List of {life_area: str, goal: str} for each selected area"
    )
    
    # Screen 5: 1-Year Compression
    one_year_goals: List[dict] = Field(
        ...,
        description="List of {life_area: str, goal: str} for yearly objectives"
    )
    
    # Screen 6: Skill Focus
    skills_focus: List[str] = Field(..., min_length=1, max_length=3)
    
    # Screen 7: Monthly Planning
    month_1_focus: str = Field(..., min_length=1, max_length=255)
    month_2_focus: Optional[str] = Field(None, max_length=255)
    
    # Screen 8: Daily Commitment
    daily_commitment_minutes: int = Field(..., ge=15, le=180)


class OnboardingStatus(BaseModel):
    """Schema for onboarding status check."""
    is_onboarded: bool
    current_step: Optional[int] = None
    can_skip_to_daily: bool = False


class OnboardingGoal(BaseModel):
    """Schema for a single onboarding goal."""
    life_area: LifeArea
    goal: str = Field(..., min_length=1, max_length=500)


class OnboardingComplete(BaseModel):
    """Schema for onboarding completion response."""
    success: bool
    message: str
    goals_created: int
    monthly_focus_set: bool
    ready_for_day_1: bool
