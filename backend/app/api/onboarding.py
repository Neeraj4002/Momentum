"""
Onboarding API Routes
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import date

from app.database import get_db
from app.models.user import User
from app.models.goal import Goal, GoalType, LifeArea
from app.schemas.onboarding import OnboardingData, OnboardingStatus, OnboardingComplete
from app.utils.dependencies import get_current_active_user

router = APIRouter()


@router.get("/status", response_model=OnboardingStatus)
async def get_onboarding_status(
    current_user: User = Depends(get_current_active_user)
):
    """
    Get current user's onboarding status.
    """
    return OnboardingStatus(
        is_onboarded=current_user.is_onboarded,
        current_step=None if current_user.is_onboarded else 1,
        can_skip_to_daily=current_user.is_onboarded
    )


@router.post("/complete", response_model=OnboardingComplete)
async def complete_onboarding(
    onboarding_data: OnboardingData,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Complete the onboarding flow and set up initial goals.
    
    Creates:
    - Long-term goals for each life area
    - Yearly goals linked to long-term goals
    - Monthly goals for the next 1-2 months
    """
    if current_user.is_onboarded:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="User has already completed onboarding"
        )
    
    goals_created = 0
    today = date.today()
    
    try:
        # Update user preferences
        current_user.time_horizon_years = onboarding_data.time_horizon_years
        current_user.daily_commitment_minutes = onboarding_data.daily_commitment_minutes
        current_user.life_areas = ",".join([area.value for area in onboarding_data.life_areas])
        
        # Create long-term goals
        long_term_goal_map = {}  # Map life_area to goal for linking
        
        for goal_data in onboarding_data.long_term_goals:
            life_area = LifeArea(goal_data.get("life_area", "other"))
            
            goal = Goal(
                user_id=current_user.id,
                goal_type=GoalType.LONG_TERM,
                title=goal_data.get("goal", ""),
                life_area=life_area,
                year=today.year + onboarding_data.time_horizon_years
            )
            db.add(goal)
            db.flush()  # Get the ID
            
            long_term_goal_map[life_area] = goal
            goals_created += 1
        
        # Create yearly goals linked to long-term goals
        yearly_goal_map = {}
        
        for goal_data in onboarding_data.one_year_goals:
            life_area = LifeArea(goal_data.get("life_area", "other"))
            parent_goal = long_term_goal_map.get(life_area)
            
            goal = Goal(
                user_id=current_user.id,
                goal_type=GoalType.YEARLY,
                parent_id=parent_goal.id if parent_goal else None,
                title=goal_data.get("goal", ""),
                life_area=life_area,
                year=today.year
            )
            db.add(goal)
            db.flush()
            
            yearly_goal_map[life_area] = goal
            goals_created += 1
        
        # Create skills as goals (can be linked to skills category)
        for skill in onboarding_data.skills_focus:
            goal = Goal(
                user_id=current_user.id,
                goal_type=GoalType.YEARLY,
                title=f"Develop skill: {skill}",
                life_area=LifeArea.SKILLS,
                year=today.year
            )
            db.add(goal)
            goals_created += 1
        
        # Create monthly goals
        # Month 1
        month1_goal = Goal(
            user_id=current_user.id,
            goal_type=GoalType.MONTHLY,
            title=onboarding_data.month_1_focus,
            year=today.year,
            month=today.month
        )
        db.add(month1_goal)
        goals_created += 1
        
        # Month 2 (if provided)
        monthly_focus_set = True
        if onboarding_data.month_2_focus:
            next_month = today.month + 1 if today.month < 12 else 1
            next_year = today.year if today.month < 12 else today.year + 1
            
            month2_goal = Goal(
                user_id=current_user.id,
                goal_type=GoalType.MONTHLY,
                title=onboarding_data.month_2_focus,
                year=next_year,
                month=next_month
            )
            db.add(month2_goal)
            goals_created += 1
        
        # Mark user as onboarded
        current_user.is_onboarded = True
        
        db.commit()
        
        return OnboardingComplete(
            success=True,
            message="Onboarding completed successfully! You're ready for Day 1.",
            goals_created=goals_created,
            monthly_focus_set=monthly_focus_set,
            ready_for_day_1=True
        )
        
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error during onboarding: {str(e)}"
        )


@router.post("/reset")
async def reset_onboarding(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Reset onboarding status (for development/testing).
    
    Clears all goals and resets onboarding flag.
    """
    # Delete all user's goals
    db.query(Goal).filter(Goal.user_id == current_user.id).delete()
    
    # Reset onboarding status
    current_user.is_onboarded = False
    current_user.time_horizon_years = None
    current_user.daily_commitment_minutes = None
    current_user.life_areas = None
    
    db.commit()
    
    return {"message": "Onboarding reset successfully"}
