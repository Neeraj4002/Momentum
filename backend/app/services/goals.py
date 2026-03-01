"""
Goals Service
"""
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_
from datetime import datetime, date
from typing import Optional, List

from app.models.goal import Goal, GoalType, LifeArea
from app.models.user import User
from app.schemas.goal import GoalCreate, GoalUpdate


class GoalService:
    """Service for handling goal operations."""
    
    def __init__(self, db: Session):
        self.db = db
    
    def create_goal(self, user: User, goal_data: GoalCreate) -> Goal:
        """
        Create a new goal.
        
        Args:
            user: Current user
            goal_data: Goal creation data
            
        Returns:
            Created Goal object
        """
        # Validate parent goal if provided
        if goal_data.parent_id:
            parent = self.get_goal(goal_data.parent_id, user.id)
            if not parent:
                raise ValueError("Parent goal not found")
            
            # Validate hierarchy
            if not self._validate_parent_child(parent.goal_type, goal_data.goal_type):
                raise ValueError(f"Cannot create {goal_data.goal_type} under {parent.goal_type}")
        
        goal = Goal(
            user_id=user.id,
            goal_type=goal_data.goal_type,
            parent_id=goal_data.parent_id,
            title=goal_data.title,
            description=goal_data.description,
            life_area=goal_data.life_area,
            year=goal_data.year,
            month=goal_data.month,
            week=goal_data.week,
            display_order=goal_data.display_order
        )
        
        self.db.add(goal)
        self.db.commit()
        self.db.refresh(goal)
        
        return goal
    
    def get_goal(self, goal_id: int, user_id: int) -> Optional[Goal]:
        """Get a specific goal by ID."""
        return self.db.query(Goal).filter(
            and_(Goal.id == goal_id, Goal.user_id == user_id)
        ).first()
    
    def get_goals(
        self,
        user_id: int,
        goal_type: Optional[GoalType] = None,
        life_area: Optional[LifeArea] = None,
        is_active: Optional[bool] = True,
        parent_id: Optional[int] = None,
        year: Optional[int] = None,
        month: Optional[int] = None,
        week: Optional[int] = None
    ) -> List[Goal]:
        """
        Get goals with optional filters.
        
        Args:
            user_id: User ID
            goal_type: Filter by goal type
            life_area: Filter by life area
            is_active: Filter by active status
            parent_id: Filter by parent goal
            year, month, week: Filter by time period
            
        Returns:
            List of matching goals
        """
        query = self.db.query(Goal).filter(Goal.user_id == user_id)
        
        if goal_type:
            query = query.filter(Goal.goal_type == goal_type)
        if life_area:
            query = query.filter(Goal.life_area == life_area)
        if is_active is not None:
            query = query.filter(Goal.is_active == is_active)
        if parent_id is not None:
            query = query.filter(Goal.parent_id == parent_id)
        if year:
            query = query.filter(Goal.year == year)
        if month:
            query = query.filter(Goal.month == month)
        if week:
            query = query.filter(Goal.week == week)
        
        return query.order_by(Goal.display_order, Goal.created_at).all()
    
    def update_goal(self, goal: Goal, update_data: GoalUpdate) -> Goal:
        """Update a goal."""
        update_dict = update_data.model_dump(exclude_unset=True)
        
        for field, value in update_dict.items():
            setattr(goal, field, value)
        
        # If marking completed, set timestamp
        if update_data.is_completed is True and not goal.completed_at:
            goal.completed_at = datetime.utcnow()
        # If uncompleting, clear timestamp
        elif update_data.is_completed is False:
            goal.completed_at = None
        
        self.db.commit()
        self.db.refresh(goal)
        
        return goal
    
    def delete_goal(self, goal: Goal) -> bool:
        """Delete a goal and its children."""
        self.db.delete(goal)
        self.db.commit()
        return True
    
    def get_goal_hierarchy(self, user_id: int) -> List[Goal]:
        """
        Get the complete goal hierarchy for a user.
        
        Returns:
            List of top-level goals with children loaded
        """
        # Get all long-term goals (roots)
        return self.db.query(Goal).filter(
            and_(
                Goal.user_id == user_id,
                Goal.goal_type == GoalType.LONG_TERM,
                Goal.is_active == True
            )
        ).order_by(Goal.display_order).all()
    
    def get_current_monthly_goals(self, user_id: int) -> List[Goal]:
        """Get active monthly goals for current month."""
        today = date.today()
        return self.get_goals(
            user_id=user_id,
            goal_type=GoalType.MONTHLY,
            year=today.year,
            month=today.month,
            is_active=True
        )
    
    def get_current_weekly_goals(self, user_id: int) -> List[Goal]:
        """Get active weekly goals for current week."""
        today = date.today()
        week_number = today.isocalendar()[1]
        return self.get_goals(
            user_id=user_id,
            goal_type=GoalType.WEEKLY,
            year=today.year,
            week=week_number,
            is_active=True
        )
    
    def complete_goal(self, goal: Goal) -> Goal:
        """Mark a goal as completed."""
        goal.is_completed = True
        goal.completed_at = datetime.utcnow()
        self.db.commit()
        self.db.refresh(goal)
        return goal
    
    def _validate_parent_child(self, parent_type: GoalType, child_type: GoalType) -> bool:
        """
        Validate that parent-child relationship is valid.
        
        Hierarchy: long_term -> yearly -> monthly -> weekly
        """
        valid_children = {
            GoalType.LONG_TERM: [GoalType.YEARLY],
            GoalType.YEARLY: [GoalType.MONTHLY],
            GoalType.MONTHLY: [GoalType.WEEKLY],
            GoalType.WEEKLY: []  # Weekly goals have tasks, not child goals
        }
        
        return child_type in valid_children.get(parent_type, [])
    
    def get_goal_with_context(self, goal: Goal) -> dict:
        """
        Get goal with its parent chain for context.
        
        Returns:
            Dict with goal and its ancestors
        """
        ancestors = []
        current = goal.parent
        
        while current:
            ancestors.append(current)
            current = current.parent
        
        return {
            "goal": goal,
            "ancestors": list(reversed(ancestors)),
            "why_context": " → ".join([a.title for a in reversed(ancestors)] + [goal.title])
        }
