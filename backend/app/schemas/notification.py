"""
Notification Schemas
"""
from pydantic import BaseModel
from typing import Optional
from datetime import time, datetime


class NotificationSettingsBase(BaseModel):
    """Base notification settings schema."""
    notifications_enabled: Optional[bool] = True
    daily_reminder_enabled: Optional[bool] = True
    daily_reminder_time: Optional[time] = time(8, 0)
    evening_checkin_enabled: Optional[bool] = True
    evening_checkin_time: Optional[time] = time(20, 0)
    motivational_messages_enabled: Optional[bool] = True


class NotificationSettingsCreate(NotificationSettingsBase):
    """Schema for creating notification settings."""
    fcm_token: Optional[str] = None


class NotificationSettingsUpdate(BaseModel):
    """Schema for updating notification settings."""
    notifications_enabled: Optional[bool] = None
    daily_reminder_enabled: Optional[bool] = None
    daily_reminder_time: Optional[time] = None
    evening_checkin_enabled: Optional[bool] = None
    evening_checkin_time: Optional[time] = None
    motivational_messages_enabled: Optional[bool] = None
    fcm_token: Optional[str] = None


class NotificationSettingsResponse(NotificationSettingsBase):
    """Response schema for notification settings."""
    id: int
    user_id: int
    fcm_token_set: bool  # Don't expose actual token
    created_at: datetime
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class RegisterDeviceRequest(BaseModel):
    """Schema for registering a device for push notifications."""
    fcm_token: str


class NotificationLogResponse(BaseModel):
    """Response schema for notification log."""
    id: int
    notification_type: str
    title: str
    body: str
    sent_at: datetime
    delivered: bool
    opened: bool
    opened_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class SendNotificationRequest(BaseModel):
    """Schema for sending a manual notification (admin only)."""
    user_id: int
    notification_type: str
    title: str
    body: str
