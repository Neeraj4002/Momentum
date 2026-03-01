"""
Notifications API Routes
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app.models.user import User
from app.models.goal import Goal, GoalType
from app.models.task import Task
from app.models.progress import Streak
from app.schemas.notification import (
    NotificationSettingsUpdate,
    NotificationSettingsResponse,
    RegisterDeviceRequest,
    NotificationLogResponse
)
from app.services.notifications import NotificationService
from app.services.tasks import TaskService
from app.utils.dependencies import get_current_active_user

router = APIRouter()


@router.get("/settings", response_model=NotificationSettingsResponse)
async def get_notification_settings(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get current notification settings for the user.
    """
    notification_service = NotificationService(db)
    settings = notification_service.get_or_create_settings(current_user.id)
    
    return NotificationSettingsResponse(
        id=settings.id,
        user_id=settings.user_id,
        notifications_enabled=settings.notifications_enabled,
        daily_reminder_enabled=settings.daily_reminder_enabled,
        daily_reminder_time=settings.daily_reminder_time,
        evening_checkin_enabled=settings.evening_checkin_enabled,
        evening_checkin_time=settings.evening_checkin_time,
        motivational_messages_enabled=settings.motivational_messages_enabled,
        fcm_token_set=settings.fcm_token is not None,
        created_at=settings.created_at,
        updated_at=settings.updated_at
    )


@router.put("/settings", response_model=NotificationSettingsResponse)
async def update_notification_settings(
    update_data: NotificationSettingsUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Update notification settings for the user.
    """
    notification_service = NotificationService(db)
    settings = notification_service.update_settings(current_user.id, update_data)
    
    return NotificationSettingsResponse(
        id=settings.id,
        user_id=settings.user_id,
        notifications_enabled=settings.notifications_enabled,
        daily_reminder_enabled=settings.daily_reminder_enabled,
        daily_reminder_time=settings.daily_reminder_time,
        evening_checkin_enabled=settings.evening_checkin_enabled,
        evening_checkin_time=settings.evening_checkin_time,
        motivational_messages_enabled=settings.motivational_messages_enabled,
        fcm_token_set=settings.fcm_token is not None,
        created_at=settings.created_at,
        updated_at=settings.updated_at
    )


@router.post("/register-device")
async def register_device(
    request: RegisterDeviceRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Register a device for push notifications.
    """
    notification_service = NotificationService(db)
    notification_service.register_device(current_user.id, request.fcm_token)
    
    return {"message": "Device registered successfully"}


@router.delete("/unregister-device")
async def unregister_device(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Unregister device from push notifications.
    """
    notification_service = NotificationService(db)
    notification_service.unregister_device(current_user.id)
    
    return {"message": "Device unregistered successfully"}


@router.get("/history", response_model=List[NotificationLogResponse])
async def get_notification_history(
    limit: int = 50,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get notification history for the user.
    """
    notification_service = NotificationService(db)
    logs = notification_service.get_notification_history(current_user.id, limit)
    
    return [NotificationLogResponse(
        id=log.id,
        notification_type=log.notification_type,
        title=log.title,
        body=log.body,
        sent_at=log.sent_at,
        delivered=log.delivered,
        opened=log.opened,
        opened_at=log.opened_at
    ) for log in logs]


@router.post("/mark-opened/{log_id}")
async def mark_notification_opened(
    log_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Mark a notification as opened/read.
    """
    notification_service = NotificationService(db)
    success = notification_service.mark_notification_opened(log_id, current_user.id)
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )
    
    return {"message": "Notification marked as opened"}


@router.get("/preview/morning")
async def preview_morning_notification(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Preview what today's morning notification would look like.
    Useful for testing and demonstration.
    """
    notification_service = NotificationService(db)
    task_service = TaskService(db)
    
    today_task = task_service.get_today_task(current_user.id)
    content = notification_service.build_morning_notification(current_user, today_task)
    
    return {
        "preview": True,
        "notification": content
    }


@router.get("/preview/evening")
async def preview_evening_notification(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Preview what today's evening check-in notification would look like.
    """
    notification_service = NotificationService(db)
    content = notification_service.build_evening_notification()
    
    return {
        "preview": True,
        "notification": content
    }


@router.get("/preview/motivational")
async def preview_motivational_notification(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Preview a motivational notification.
    """
    notification_service = NotificationService(db)
    
    # Get user's streak
    streak = db.query(Streak).filter(Streak.user_id == current_user.id).first()
    
    # Get user's long-term goal
    long_term_goal = db.query(Goal).filter(
        Goal.user_id == current_user.id,
        Goal.goal_type == GoalType.LONG_TERM
    ).first()
    
    content = notification_service.build_motivational_notification(
        current_user, 
        streak, 
        long_term_goal
    )
    
    return {
        "preview": True,
        "notification": content
    }
