"""
Goal Model - Hierarchical Goal System
"""
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey, Enum as SQLEnum
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime
import enum

from app.database import Base


class GoalType(str, enum.Enum):
    """Types of goals in the hierarchy."""
    LONG_TERM = "long_term"     # 5-10 year vision
    YEARLY = "yearly"           # Annual goals
    MONTHLY = "monthly"         # Monthly focus
    WEEKLY = "weekly"           # Weekly objectives


class LifeArea(str, enum.Enum):
    """Life areas that goals can belong to."""
    CAREER = "career"
    SKILLS = "skills"
    MONEY = "money"
    HEALTH = "health"
    SIDE_PROJECTS = "side_projects"
    HIGHER_STUDIES = "higher_studies"
    OTHER = "other"


class Goal(Base):
    """
    Hierarchical goal model.
    
    Supports the goal hierarchy:
    - Long-term (5-10 years): Direction/Theme
    - Yearly: Concrete annual objectives
    - Monthly: Monthly focus areas
    - Weekly: Specific weekly goals
    """
    
    __tablename__ = "goals"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Goal hierarchy
    goal_type = Column(SQLEnum(GoalType), nullable=False, index=True)
    parent_id = Column(Integer, ForeignKey("goals.id", ondelete="SET NULL"), nullable=True, index=True)
    
    # Goal content
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    life_area = Column(SQLEnum(LifeArea), nullable=True)
    
    # Time frame
    year = Column(Integer, nullable=True)  # For yearly/monthly/weekly goals
    month = Column(Integer, nullable=True)  # 1-12, for monthly goals
    week = Column(Integer, nullable=True)   # 1-52, for weekly goals
    
    # Status
    is_active = Column(Boolean, default=True)
    is_completed = Column(Boolean, default=False)
    completed_at = Column(DateTime(timezone=True), nullable=True)
    
    # Order for display
    display_order = Column(Integer, default=0)
    
    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relationships
    user = relationship("User", back_populates="goals")
    parent = relationship("Goal", remote_side=[id], backref="children")
    tasks = relationship("Task", back_populates="goal", cascade="all, delete-orphan")
    
    def __repr__(self):
        return f"<Goal(id={self.id}, type={self.goal_type}, title={self.title[:30]})>"
    
    def mark_completed(self):
        """Mark goal as completed."""
        self.is_completed = True
        self.completed_at = datetime.utcnow()
    
    @property
    def progress_percentage(self) -> float:
        """Calculate progress based on completed child goals or tasks."""
        if self.goal_type == GoalType.WEEKLY:
            # For weekly goals, calculate from tasks
            if not self.tasks:
                return 0.0
            completed = sum(1 for t in self.tasks if t.is_completed)
            return (completed / len(self.tasks)) * 100
        else:
            # For other goals, calculate from child goals
            if not self.children:
                return 100.0 if self.is_completed else 0.0
            completed = sum(1 for c in self.children if c.is_completed)
            return (completed / len(self.children)) * 100
