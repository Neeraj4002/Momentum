"""Add notification tables

Revision ID: 002_notifications
Revises: 001_initial
Create Date: 2026-02-02

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision: str = '002_notifications'
down_revision: Union[str, None] = '001_initial'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Create notification_settings table
    op.create_table(
        'notification_settings',
        sa.Column('id', sa.Integer(), nullable=False),
        sa.Column('user_id', sa.Integer(), nullable=False),
        sa.Column('notifications_enabled', sa.Boolean(), default=True),
        sa.Column('daily_reminder_enabled', sa.Boolean(), default=True),
        sa.Column('daily_reminder_time', sa.Time(), default='08:00:00'),
        sa.Column('evening_checkin_enabled', sa.Boolean(), default=True),
        sa.Column('evening_checkin_time', sa.Time(), default='20:00:00'),
        sa.Column('motivational_messages_enabled', sa.Boolean(), default=True),
        sa.Column('fcm_token', sa.String(512), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), server_default=sa.func.now()),
        sa.Column('updated_at', sa.DateTime(timezone=True), onupdate=sa.func.now()),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
        sa.UniqueConstraint('user_id')
    )
    op.create_index('ix_notification_settings_id', 'notification_settings', ['id'])
    op.create_index('ix_notification_settings_user_id', 'notification_settings', ['user_id'])
    
    # Create notification_logs table
    op.create_table(
        'notification_logs',
        sa.Column('id', sa.Integer(), nullable=False),
        sa.Column('user_id', sa.Integer(), nullable=False),
        sa.Column('notification_type', sa.String(50), nullable=False),
        sa.Column('title', sa.String(255), nullable=False),
        sa.Column('body', sa.Text(), nullable=False),
        sa.Column('sent_at', sa.DateTime(timezone=True), server_default=sa.func.now()),
        sa.Column('delivered', sa.Boolean(), default=False),
        sa.Column('opened', sa.Boolean(), default=False),
        sa.Column('opened_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('error_message', sa.Text(), nullable=True),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('ix_notification_logs_id', 'notification_logs', ['id'])
    op.create_index('ix_notification_logs_user_id', 'notification_logs', ['user_id'])


def downgrade() -> None:
    op.drop_table('notification_logs')
    op.drop_table('notification_settings')
