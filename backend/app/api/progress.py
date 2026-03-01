"""
Progress API Routes
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import Optional
from datetime import date, timedelta

from app.database import get_db
from app.models.user import User
from app.schemas.progress import (
    CheckInCreate, CheckInResponse, StreakResponse, ProgressStats
)
from app.services.progress import ProgressService
from app.utils.dependencies import get_current_active_user

router = APIRouter()


@router.get("/streak", response_model=StreakResponse)
async def get_streak(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get current user's streak information.
    """
    progress_service = ProgressService(db)
    return progress_service.get_streak_response(current_user.id)


@router.post("/checkin", response_model=CheckInResponse)
async def create_checkin(
    checkin_data: CheckInCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Create a daily check-in.
    
    End-of-day prompt: "Did you work on your goal today?"
    Options: Yes, A little, No
    """
    progress_service = ProgressService(db)
    
    checkin = progress_service.create_checkin(current_user, checkin_data)
    
    return CheckInResponse(
        id=checkin.id,
        user_id=checkin.user_id,
        check_in_date=checkin.check_in_date,
        response=checkin.response,
        notes=checkin.notes,
        energy_level=checkin.energy_level,
        created_at=checkin.created_at,
        counts_for_streak=checkin.counts_for_streak
    )


@router.get("/checkins")
async def get_checkins(
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    limit: int = Query(default=30, ge=1, le=365),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get check-in history.
    """
    progress_service = ProgressService(db)
    
    # Default to last 30 days if no dates specified
    if not start_date and not end_date:
        end_date = date.today()
        start_date = end_date - timedelta(days=limit)
    
    checkins = progress_service.get_checkins(
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date
    )
    
    return {
        "checkins": [
            CheckInResponse(
                id=c.id,
                user_id=c.user_id,
                check_in_date=c.check_in_date,
                response=c.response,
                notes=c.notes,
                energy_level=c.energy_level,
                created_at=c.created_at,
                counts_for_streak=c.counts_for_streak
            )
            for c in checkins
        ],
        "total": len(checkins)
    }


@router.get("/today")
async def get_today_status(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get today's progress status.
    
    Includes task completion status and whether check-in is done.
    """
    progress_service = ProgressService(db)
    
    today_checkin = progress_service.get_today_checkin(current_user.id)
    streak = progress_service.get_streak_response(current_user.id)
    
    return {
        "date": date.today(),
        "has_checked_in": today_checkin is not None,
        "check_in_response": today_checkin.response if today_checkin else None,
        "current_streak": streak.current_streak,
        "streak_active": streak.is_streak_active
    }


@router.get("/stats", response_model=ProgressStats)
async def get_progress_stats(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get comprehensive progress statistics.
    
    Includes task completion rates, time tracking, and goal progress.
    """
    progress_service = ProgressService(db)
    return progress_service.get_progress_stats(current_user.id)


@router.get("/weekly-review")
async def get_weekly_review(
    week_start: Optional[date] = None,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get weekly review data.
    
    Summarizes the week's progress for reflection.
    """
    progress_service = ProgressService(db)
    
    review = progress_service.get_weekly_review(current_user.id, week_start)
    
    return {
        "week_start": review["week_start"],
        "week_end": review["week_end"],
        "tasks_planned": review["tasks_planned"],
        "tasks_completed": review["tasks_completed"],
        "completion_rate": round(review["completion_rate"], 1),
        "total_minutes": review["total_minutes"],
        "total_hours": round(review["total_minutes"] / 60, 1),
        "check_ins": [
            {
                "date": c.check_in_date,
                "response": c.response,
                "notes": c.notes
            }
            for c in review["check_ins"]
        ]
    }


@router.get("/daily-insight")
async def get_daily_insight(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get daily insight message.
    
    Provides context-aware encouragement based on progress.
    """
    progress_service = ProgressService(db)
    
    streak_info = progress_service.get_streak_response(current_user.id)
    stats = progress_service.get_progress_stats(current_user.id)
    
    # Generate insight message based on state
    if streak_info.current_streak >= 7:
        message = f"Amazing! You're on a {streak_info.current_streak}-day streak!"
        encouragement = "Keep the momentum going."
    elif streak_info.current_streak >= 3:
        message = f"You're building consistency with a {streak_info.current_streak}-day streak."
        encouragement = "Every day counts."
    elif streak_info.is_streak_active:
        message = "You worked yesterday. Keep it up today!"
        encouragement = "Small steps lead to big progress."
    else:
        message = "Today is a fresh start."
        encouragement = "Focus on one task at a time."
    
    # Adjust based on completion rate
    if stats.task_completion_rate >= 80:
        streak_status = "You're crushing it!"
    elif stats.task_completion_rate >= 50:
        streak_status = "Good progress this month."
    else:
        streak_status = "Focus on consistency over perfection."
    
    return {
        "message": message,
        "streak_status": streak_status,
        "encouragement": encouragement,
        "current_streak": streak_info.current_streak,
        "completion_rate": stats.task_completion_rate
    }


@router.get("/calendar")
async def get_calendar_data(
    year: int = Query(default=None),
    month: int = Query(default=None, ge=1, le=12),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get calendar data showing activity for each day.
    
    Useful for visualizing progress over time.
    """
    progress_service = ProgressService(db)
    
    # Default to current month
    today = date.today()
    year = year or today.year
    month = month or today.month
    
    # Get first and last day of month
    first_day = date(year, month, 1)
    if month == 12:
        last_day = date(year + 1, 1, 1) - timedelta(days=1)
    else:
        last_day = date(year, month + 1, 1) - timedelta(days=1)
    
    checkins = progress_service.get_checkins(
        user_id=current_user.id,
        start_date=first_day,
        end_date=last_day
    )
    
    # Build calendar data
    calendar_data = {}
    for checkin in checkins:
        date_key = checkin.check_in_date.isoformat()
        calendar_data[date_key] = {
            "has_activity": True,
            "response": checkin.response,
            "counts_for_streak": checkin.counts_for_streak
        }
    
    return {
        "year": year,
        "month": month,
        "days": calendar_data,
        "total_active_days": sum(1 for d in calendar_data.values() if d["counts_for_streak"])
    }
