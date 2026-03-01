"""
Notification Service
"""
from sqlalchemy.orm import Session
from datetime import datetime, date, time
from typing import Optional, List
import random

from app.models.notification import (
    NotificationSettings, 
    NotificationLog, 
    MORNING_TEMPLATES, 
    EVENING_TEMPLATES, 
    MOTIVATIONAL_TEMPLATES
)
from app.models.user import User
from app.models.task import Task
from app.models.goal import Goal, GoalType
from app.models.progress import Streak
from app.schemas.notification import NotificationSettingsCreate, NotificationSettingsUpdate


class NotificationService:
    """Service for handling notifications."""
    
    def __init__(self, db: Session):
        self.db = db
    
    def get_or_create_settings(self, user_id: int) -> NotificationSettings:
        """Get or create notification settings for a user."""
        settings = self.db.query(NotificationSettings).filter(
            NotificationSettings.user_id == user_id
        ).first()
        
        if not settings:
            settings = NotificationSettings(user_id=user_id)
            self.db.add(settings)
            self.db.commit()
            self.db.refresh(settings)
        
        return settings
    
    def update_settings(
        self, 
        user_id: int, 
        update_data: NotificationSettingsUpdate
    ) -> NotificationSettings:
        """Update notification settings."""
        settings = self.get_or_create_settings(user_id)
        
        update_dict = update_data.model_dump(exclude_unset=True)
        for field, value in update_dict.items():
            setattr(settings, field, value)
        
        self.db.commit()
        self.db.refresh(settings)
        
        return settings
    
    def register_device(self, user_id: int, fcm_token: str) -> NotificationSettings:
        """Register a device for push notifications."""
        settings = self.get_or_create_settings(user_id)
        settings.fcm_token = fcm_token
        self.db.commit()
        self.db.refresh(settings)
        return settings
    
    def unregister_device(self, user_id: int) -> bool:
        """Remove FCM token to stop push notifications."""
        settings = self.get_or_create_settings(user_id)
        settings.fcm_token = None
        self.db.commit()
        return True
    
    def build_morning_notification(self, user: User, task: Optional[Task]) -> dict:
        """Build morning reminder notification content."""
        template = random.choice(MORNING_TEMPLATES)
        
        task_title = task.title if task else "your daily task"
        commitment = user.daily_commitment_minutes or 30
        
        return {
            "title": template["title"],
            "body": template["body"].format(
                task_title=task_title,
                commitment_minutes=commitment
            )
        }
    
    def build_evening_notification(self) -> dict:
        """Build evening check-in notification content."""
        template = random.choice(EVENING_TEMPLATES)
        return {"title": template["title"], "body": template["body"]}
    
    def build_motivational_notification(
        self, 
        user: User, 
        streak: Optional[Streak], 
        long_term_goal: Optional[Goal]
    ) -> dict:
        """Build motivational notification content."""
        # Filter templates based on available data
        available_templates = []
        
        if long_term_goal:
            available_templates.append(MOTIVATIONAL_TEMPLATES[0])  # "Remember why you started"
        
        if streak and streak.current_streak > 0:
            available_templates.append(MOTIVATIONAL_TEMPLATES[1])  # Streak notification
        
        # Always include generic motivational message
        available_templates.append(MOTIVATIONAL_TEMPLATES[2])
        
        template = random.choice(available_templates)
        
        return {
            "title": template["title"],
            "body": template["body"].format(
                long_term_goal=long_term_goal.title if long_term_goal else "your goals",
                streak_count=streak.current_streak if streak else 0
            )
        }
    
    def log_notification(
        self,
        user_id: int,
        notification_type: str,
        title: str,
        body: str,
        delivered: bool = False,
        error_message: Optional[str] = None
    ) -> NotificationLog:
        """Log a sent notification."""
        log = NotificationLog(
            user_id=user_id,
            notification_type=notification_type,
            title=title,
            body=body,
            delivered=delivered,
            error_message=error_message
        )
        self.db.add(log)
        self.db.commit()
        self.db.refresh(log)
        return log
    
    def mark_notification_opened(self, log_id: int, user_id: int) -> bool:
        """Mark a notification as opened."""
        log = self.db.query(NotificationLog).filter(
            NotificationLog.id == log_id,
            NotificationLog.user_id == user_id
        ).first()
        
        if log:
            log.opened = True
            log.opened_at = datetime.utcnow()
            self.db.commit()
            return True
        return False
    
    def get_notification_history(
        self, 
        user_id: int, 
        limit: int = 50
    ) -> List[NotificationLog]:
        """Get notification history for a user."""
        return self.db.query(NotificationLog).filter(
            NotificationLog.user_id == user_id
        ).order_by(NotificationLog.sent_at.desc()).limit(limit).all()
    
    def get_users_for_reminder(
        self, 
        reminder_type: str, 
        target_time: time
    ) -> List[User]:
        """
        Get users who should receive a reminder at the specified time.
        
        Args:
            reminder_type: 'morning' or 'evening'
            target_time: The time to check against
        """
        query = self.db.query(User).join(NotificationSettings)
        
        if reminder_type == 'morning':
            query = query.filter(
                NotificationSettings.notifications_enabled == True,
                NotificationSettings.daily_reminder_enabled == True,
                NotificationSettings.daily_reminder_time == target_time,
                NotificationSettings.fcm_token.isnot(None)
            )
        elif reminder_type == 'evening':
            query = query.filter(
                NotificationSettings.notifications_enabled == True,
                NotificationSettings.evening_checkin_enabled == True,
                NotificationSettings.evening_checkin_time == target_time,
                NotificationSettings.fcm_token.isnot(None)
            )
        
        return query.all()
    
    def has_sent_today(self, user_id: int, notification_type: str) -> bool:
        """Check if a notification of this type was already sent today."""
        today = date.today()
        existing = self.db.query(NotificationLog).filter(
            NotificationLog.user_id == user_id,
            NotificationLog.notification_type == notification_type,
            NotificationLog.sent_at >= datetime.combine(today, time.min)
        ).first()
        return existing is not None
