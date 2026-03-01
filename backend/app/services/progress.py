"""
Progress Service
"""
from sqlalchemy.orm import Session
from sqlalchemy import and_, func
from datetime import datetime, date, timedelta
from typing import Optional, List

from app.models.progress import DailyCheckIn, Streak, TimerSession, CheckInResponse as CheckInResponseEnum
from app.models.task import Task, TaskStatus
from app.models.goal import Goal
from app.models.user import User
from app.schemas.progress import CheckInCreate, StreakResponse, ProgressStats


class ProgressService:
    """Service for handling progress tracking operations."""
    
    def __init__(self, db: Session):
        self.db = db
    
    def create_checkin(self, user: User, checkin_data: CheckInCreate) -> DailyCheckIn:
        """
        Create a daily check-in.
        
        Args:
            user: Current user
            checkin_data: Check-in data
            
        Returns:
            Created check-in
        """
        checkin_date = checkin_data.check_in_date or date.today()
        
        # Check if already checked in today
        existing = self.db.query(DailyCheckIn).filter(
            and_(
                DailyCheckIn.user_id == user.id,
                DailyCheckIn.check_in_date == checkin_date
            )
        ).first()
        
        if existing:
            # Update existing
            existing.response = checkin_data.response
            existing.notes = checkin_data.notes
            existing.energy_level = checkin_data.energy_level
            self.db.commit()
            self.db.refresh(existing)
            checkin = existing
        else:
            # Create new
            checkin = DailyCheckIn(
                user_id=user.id,
                check_in_date=checkin_date,
                response=checkin_data.response,
                notes=checkin_data.notes,
                energy_level=checkin_data.energy_level
            )
            self.db.add(checkin)
            self.db.commit()
            self.db.refresh(checkin)
        
        # Update streak if positive response
        if checkin.counts_for_streak:
            self.update_streak(user, checkin_date)
        
        return checkin
    
    def get_streak(self, user_id: int) -> Optional[Streak]:
        """Get user's streak record."""
        return self.db.query(Streak).filter(Streak.user_id == user_id).first()
    
    def get_streak_response(self, user_id: int) -> StreakResponse:
        """Get streak information as response object."""
        streak = self.get_streak(user_id)
        
        if not streak:
            return StreakResponse(
                current_streak=0,
                best_streak=0,
                is_streak_active=False
            )
        
        # Check if streak is still active
        is_active = False
        if streak.last_active_date:
            days_since = (date.today() - streak.last_active_date).days
            is_active = days_since <= 1
        
        return StreakResponse(
            current_streak=streak.current_streak,
            current_streak_start=streak.current_streak_start,
            best_streak=streak.best_streak,
            best_streak_start=streak.best_streak_start,
            best_streak_end=streak.best_streak_end,
            last_active_date=streak.last_active_date,
            is_streak_active=is_active
        )
    
    def update_streak(self, user: User, activity_date: date = None) -> Streak:
        """
        Update streak based on activity.
        
        Args:
            user: User
            activity_date: Date of activity
            
        Returns:
            Updated streak
        """
        activity_date = activity_date or date.today()
        
        streak = self.get_streak(user.id)
        if not streak:
            streak = Streak(user_id=user.id)
            self.db.add(streak)
        
        streak.record_activity(activity_date)
        self.db.commit()
        self.db.refresh(streak)
        
        return streak
    
    def get_checkins(
        self,
        user_id: int,
        start_date: Optional[date] = None,
        end_date: Optional[date] = None
    ) -> List[DailyCheckIn]:
        """Get check-ins for a date range."""
        query = self.db.query(DailyCheckIn).filter(DailyCheckIn.user_id == user_id)
        
        if start_date:
            query = query.filter(DailyCheckIn.check_in_date >= start_date)
        if end_date:
            query = query.filter(DailyCheckIn.check_in_date <= end_date)
        
        return query.order_by(DailyCheckIn.check_in_date.desc()).all()
    
    def get_today_checkin(self, user_id: int) -> Optional[DailyCheckIn]:
        """Get today's check-in if exists."""
        return self.db.query(DailyCheckIn).filter(
            and_(
                DailyCheckIn.user_id == user_id,
                DailyCheckIn.check_in_date == date.today()
            )
        ).first()
    
    def get_progress_stats(self, user_id: int) -> ProgressStats:
        """
        Calculate comprehensive progress statistics.
        
        Args:
            user_id: User ID
            
        Returns:
            ProgressStats object
        """
        today = date.today()
        week_start = today - timedelta(days=today.weekday())
        month_start = today.replace(day=1)
        
        # Streak info
        streak = self.get_streak(user_id)
        current_streak = streak.current_streak if streak else 0
        best_streak = streak.best_streak if streak else 0
        
        # Task completion
        tasks_today = self.db.query(Task).filter(
            and_(Task.user_id == user_id, Task.scheduled_date == today)
        ).all()
        
        tasks_this_week = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date >= week_start,
                Task.scheduled_date <= today
            )
        ).all()
        
        tasks_this_month = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date >= month_start,
                Task.scheduled_date <= today
            )
        ).all()
        
        completed_today = sum(1 for t in tasks_today if t.is_completed)
        completed_week = sum(1 for t in tasks_this_week if t.is_completed)
        completed_month = sum(1 for t in tasks_this_month if t.is_completed)
        
        total_tasks_month = len(tasks_this_month)
        completion_rate = (completed_month / total_tasks_month * 100) if total_tasks_month > 0 else 0
        
        # Time tracking
        minutes_today = sum(t.actual_minutes for t in tasks_today)
        minutes_week = sum(t.actual_minutes for t in tasks_this_week)
        minutes_month = sum(t.actual_minutes for t in tasks_this_month)
        
        days_with_tasks = len(set(t.scheduled_date for t in tasks_this_month))
        avg_daily = minutes_month / days_with_tasks if days_with_tasks > 0 else 0
        
        # Goals
        active_goals = self.db.query(Goal).filter(
            and_(Goal.user_id == user_id, Goal.is_active == True)
        ).count()
        
        completed_goals_month = self.db.query(Goal).filter(
            and_(
                Goal.user_id == user_id,
                Goal.is_completed == True,
                Goal.completed_at >= month_start
            )
        ).count()
        
        # Days active
        active_days_week = len(set(t.scheduled_date for t in tasks_this_week if t.is_completed))
        active_days_month = len(set(t.scheduled_date for t in tasks_this_month if t.is_completed))
        
        return ProgressStats(
            current_streak=current_streak,
            best_streak=best_streak,
            tasks_completed_today=completed_today,
            tasks_completed_this_week=completed_week,
            tasks_completed_this_month=completed_month,
            task_completion_rate=round(completion_rate, 1),
            total_minutes_today=minutes_today,
            total_minutes_this_week=minutes_week,
            total_minutes_this_month=minutes_month,
            average_daily_minutes=round(avg_daily, 1),
            active_goals_count=active_goals,
            completed_goals_this_month=completed_goals_month,
            days_active_this_week=active_days_week,
            days_active_this_month=active_days_month
        )
    
    def record_timer_activity(self, user: User, task: Task) -> None:
        """Record that timer was used, update streak."""
        self.update_streak(user)
    
    def get_weekly_review(self, user_id: int, week_start: Optional[date] = None) -> dict:
        """
        Get data for weekly review.
        
        Args:
            user_id: User ID
            week_start: Start of week (defaults to current week)
            
        Returns:
            Dict with weekly review data
        """
        if not week_start:
            today = date.today()
            week_start = today - timedelta(days=today.weekday())
        
        week_end = week_start + timedelta(days=6)
        
        # Get tasks for the week
        tasks = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date >= week_start,
                Task.scheduled_date <= week_end
            )
        ).all()
        
        # Get check-ins
        checkins = self.get_checkins(user_id, week_start, week_end)
        
        return {
            "week_start": week_start,
            "week_end": week_end,
            "tasks_planned": len(tasks),
            "tasks_completed": sum(1 for t in tasks if t.is_completed),
            "total_minutes": sum(t.actual_minutes for t in tasks),
            "check_ins": checkins,
            "completion_rate": (sum(1 for t in tasks if t.is_completed) / len(tasks) * 100) if tasks else 0
        }
