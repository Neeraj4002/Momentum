"""
Notification Model - Daily Motivation System
"""
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey, Time
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime, time

from app.database import Base


class NotificationSettings(Base):
    """
    User notification preferences.
    
    Controls when and how notifications are delivered.
    """
    
    __tablename__ = "notification_settings"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, unique=True, index=True)
    
    # Master toggle
    notifications_enabled = Column(Boolean, default=True)
    
    # Daily reminder settings
    daily_reminder_enabled = Column(Boolean, default=True)
    daily_reminder_time = Column(Time, default=time(8, 0))  # Default: 8 AM
    
    # Evening check-in reminder
    evening_checkin_enabled = Column(Boolean, default=True)
    evening_checkin_time = Column(Time, default=time(20, 0))  # Default: 8 PM
    
    # Motivational messages
    motivational_messages_enabled = Column(Boolean, default=True)
    
    # Device tokens for push notifications
    fcm_token = Column(String(512), nullable=True)  # Firebase Cloud Messaging
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    user = relationship("User", back_populates="notification_settings")
    
    def __repr__(self):
        return f"<NotificationSettings(user_id={self.user_id}, enabled={self.notifications_enabled})>"


class NotificationLog(Base):
    """
    Log of sent notifications.
    
    Used for tracking and avoiding duplicate notifications.
    """
    
    __tablename__ = "notification_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Notification content
    notification_type = Column(String(50), nullable=False)  # daily_reminder, evening_checkin, motivational
    title = Column(String(255), nullable=False)
    body = Column(Text, nullable=False)
    
    # Delivery status
    sent_at = Column(DateTime(timezone=True), server_default=func.now())
    delivered = Column(Boolean, default=False)
    opened = Column(Boolean, default=False)
    opened_at = Column(DateTime(timezone=True), nullable=True)
    
    # Error tracking
    error_message = Column(Text, nullable=True)
    
    def __repr__(self):
        return f"<NotificationLog(id={self.id}, type={self.notification_type})>"


# Template-based notification messages
MORNING_TEMPLATES = [
    {
        "title": "Time to focus 🎯",
        "body": "Your daily task is waiting: {task_title}"
    },
    {
        "title": "Ready to make progress?",
        "body": "Today's focus: {task_title}"
    },
    {
        "title": "Small steps, big results",
        "body": "{commitment_minutes} minutes on: {task_title}"
    },
    {
        "title": "Your future self will thank you",
        "body": "Work on: {task_title}"
    },
    {
        "title": "Direction over time",
        "body": "Today's task: {task_title}"
    },
]

EVENING_TEMPLATES = [
    {
        "title": "Quick check-in ✨",
        "body": "Did you work on your goal today?"
    },
    {
        "title": "How did today go?",
        "body": "Take a moment to reflect on your progress"
    },
    {
        "title": "End of day",
        "body": "Mark your progress before signing off"
    },
]

MOTIVATIONAL_TEMPLATES = [
    {
        "title": "Remember why you started",
        "body": "You're working toward: {long_term_goal}"
    },
    {
        "title": "Consistency beats intensity",
        "body": "You're on a {streak_count}-day streak! 🔥"
    },
    {
        "title": "Progress is progress",
        "body": "Every minute counts toward your goals"
    },
]
