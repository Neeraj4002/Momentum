"""
Tasks Service
"""
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_
from datetime import datetime, date, timedelta
from typing import Optional, List

from app.models.task import Task, TaskStatus
from app.models.goal import Goal, GoalType
from app.models.progress import TimerSession
from app.models.user import User
from app.schemas.task import TaskCreate, TaskUpdate


class TaskService:
    """Service for handling task operations."""
    
    def __init__(self, db: Session):
        self.db = db
    
    def create_task(self, user: User, task_data: TaskCreate) -> Task:
        """
        Create a new task.
        
        Args:
            user: Current user
            task_data: Task creation data
            
        Returns:
            Created Task object
        """
        # If primary task and already exists for the day, make new one secondary
        if task_data.is_primary:
            existing_primary = self.get_today_primary_task(user.id, task_data.scheduled_date)
            if existing_primary:
                task_data.is_primary = False
        
        # Get why context from goal if available
        why_context = task_data.why_context
        if task_data.goal_id and not why_context:
            goal = self.db.query(Goal).filter(Goal.id == task_data.goal_id).first()
            if goal:
                why_context = self._build_why_context(goal)
        
        task = Task(
            user_id=user.id,
            goal_id=task_data.goal_id,
            title=task_data.title,
            description=task_data.description,
            why_context=why_context,
            scheduled_date=task_data.scheduled_date,
            estimated_minutes=task_data.estimated_minutes or user.daily_commitment_minutes,
            is_primary=task_data.is_primary
        )
        
        self.db.add(task)
        self.db.commit()
        self.db.refresh(task)
        
        return task
    
    def get_task(self, task_id: int, user_id: int) -> Optional[Task]:
        """Get a specific task by ID."""
        return self.db.query(Task).filter(
            and_(Task.id == task_id, Task.user_id == user_id)
        ).first()
    
    def get_today_task(self, user_id: int) -> Optional[Task]:
        """
        Get today's task for a user.
        Prioritizes: primary task > any pending task for today.
        """
        today = date.today()
        
        # First, try to get the primary task for today
        primary_task = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date == today,
                Task.is_primary == True,
                Task.status != TaskStatus.COMPLETED,
                Task.status != TaskStatus.SKIPPED
            )
        ).first()
        
        if primary_task:
            return primary_task
        
        # Fallback: get any pending/in-progress task scheduled for today
        fallback_task = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date == today,
                Task.status.in_([TaskStatus.PENDING, TaskStatus.IN_PROGRESS])
            )
        ).order_by(Task.created_at.asc()).first()
        
        return fallback_task
    
    def get_today_primary_task(self, user_id: int, for_date: date) -> Optional[Task]:
        """Get primary task for a specific date."""
        return self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date == for_date,
                Task.is_primary == True
            )
        ).first()
    
    def get_tasks(
        self,
        user_id: int,
        start_date: Optional[date] = None,
        end_date: Optional[date] = None,
        status: Optional[TaskStatus] = None,
        goal_id: Optional[int] = None,
        include_completed: bool = True
    ) -> List[Task]:
        """
        Get tasks with optional filters.
        
        Args:
            user_id: User ID
            start_date: Filter from this date
            end_date: Filter until this date
            status: Filter by status
            goal_id: Filter by associated goal
            include_completed: Include completed tasks
            
        Returns:
            List of matching tasks
        """
        query = self.db.query(Task).filter(Task.user_id == user_id)
        
        if start_date:
            query = query.filter(Task.scheduled_date >= start_date)
        if end_date:
            query = query.filter(Task.scheduled_date <= end_date)
        if status:
            query = query.filter(Task.status == status)
        if goal_id:
            query = query.filter(Task.goal_id == goal_id)
        if not include_completed:
            query = query.filter(Task.is_completed == False)
        
        return query.order_by(Task.scheduled_date.desc(), Task.is_primary.desc()).all()
    
    def update_task(self, task: Task, update_data: TaskUpdate) -> Task:
        """Update a task."""
        update_dict = update_data.model_dump(exclude_unset=True)
        
        # Handle uncompleting a task (status changed back to pending)
        if 'status' in update_dict:
            new_status = update_dict['status']
            if new_status in [TaskStatus.PENDING, TaskStatus.IN_PROGRESS]:
                # Clear completion data when reverting to non-completed state
                task.is_completed = False
                task.completed_at = None
        
        for field, value in update_dict.items():
            setattr(task, field, value)
        
        self.db.commit()
        self.db.refresh(task)
        
        return task
    
    def delete_task(self, task: Task) -> bool:
        """Delete a task."""
        self.db.delete(task)
        self.db.commit()
        return True
    
    def start_timer(self, task: Task) -> Task:
        """Start the timer for a task."""
        if task.timer_started_at:
            raise ValueError("Timer already running")
        
        task.timer_started_at = datetime.utcnow()
        task.status = TaskStatus.IN_PROGRESS
        
        # Create timer session
        session = TimerSession(
            user_id=task.user_id,
            task_id=task.id,
            started_at=datetime.utcnow()
        )
        self.db.add(session)
        
        self.db.commit()
        self.db.refresh(task)
        
        return task
    
    def stop_timer(self, task: Task, complete: bool = False) -> Task:
        """
        Stop the timer for a task.
        
        Args:
            task: Task to stop timer for
            complete: Whether to mark task as completed
        """
        if not task.timer_started_at:
            raise ValueError("Timer not running")
        
        # Calculate elapsed time
        elapsed = datetime.utcnow() - task.timer_started_at
        minutes = int(elapsed.total_seconds() / 60)
        task.actual_minutes += minutes
        
        # End current timer session
        session = self.db.query(TimerSession).filter(
            and_(
                TimerSession.task_id == task.id,
                TimerSession.ended_at == None
            )
        ).first()
        
        if session:
            session.end_session(completed=complete)
        
        task.timer_started_at = None
        
        if complete:
            task.is_completed = True
            task.status = TaskStatus.COMPLETED
            task.completed_at = datetime.utcnow()
        else:
            task.status = TaskStatus.PENDING
        
        self.db.commit()
        self.db.refresh(task)
        
        return task
    
    def complete_task(self, task: Task, partial: bool = False) -> Task:
        """Mark task as completed."""
        # Stop timer if running
        if task.timer_started_at:
            self.stop_timer(task, complete=True)
        else:
            task.is_completed = True
            task.status = TaskStatus.PARTIAL if partial else TaskStatus.COMPLETED
            task.completed_at = datetime.utcnow()
            self.db.commit()
            self.db.refresh(task)
        
        return task
    
    def skip_task(self, task: Task) -> Task:
        """Skip a task."""
        if task.timer_started_at:
            self.stop_timer(task, complete=False)
        
        task.status = TaskStatus.SKIPPED
        self.db.commit()
        self.db.refresh(task)
        
        return task
    
    def generate_tasks_from_weekly_goal(
        self,
        user: User,
        goal: Goal,
        days: int = 5,
        start_date: Optional[date] = None
    ) -> List[Task]:
        """
        Generate daily tasks from a weekly goal.
        
        Args:
            user: User
            goal: Weekly goal to generate tasks from
            days: Number of days to create tasks for
            start_date: Start date for tasks
            
        Returns:
            List of created tasks
        """
        if goal.goal_type != GoalType.WEEKLY:
            raise ValueError("Can only generate tasks from weekly goals")
        
        start = start_date or date.today()
        tasks = []
        
        for i in range(days):
            task_date = start + timedelta(days=i)
            
            # Skip if task already exists for this date
            existing = self.get_today_primary_task(user.id, task_date)
            if existing:
                continue
            
            task = Task(
                user_id=user.id,
                goal_id=goal.id,
                title=f"Work on: {goal.title}",
                why_context=self._build_why_context(goal),
                scheduled_date=task_date,
                estimated_minutes=user.daily_commitment_minutes,
                is_primary=True
            )
            self.db.add(task)
            tasks.append(task)
        
        self.db.commit()
        return tasks
    
    def get_week_tasks(self, user_id: int, week_start: Optional[date] = None) -> List[Task]:
        """
        Get all tasks for display in weekly view.
        Returns current week tasks PLUS all future pending tasks.
        """
        today = date.today()
        
        if not week_start:
            week_start = today - timedelta(days=today.weekday())
        
        week_end = week_start + timedelta(days=6)
        
        # Get current week tasks
        current_week_tasks = self.get_tasks(
            user_id=user_id,
            start_date=week_start,
            end_date=week_end
        )
        
        # Also get future tasks beyond this week (so they show up)
        future_tasks = self.db.query(Task).filter(
            and_(
                Task.user_id == user_id,
                Task.scheduled_date > week_end,
                Task.status.in_([TaskStatus.PENDING, TaskStatus.IN_PROGRESS])
            )
        ).order_by(Task.scheduled_date.asc()).all()
        
        # Combine and dedupe
        all_tasks = list(current_week_tasks)
        task_ids = {t.id for t in current_week_tasks}
        for task in future_tasks:
            if task.id not in task_ids:
                all_tasks.append(task)
        
        return all_tasks
    
    def _build_why_context(self, goal: Goal) -> str:
        """Build why context from goal hierarchy."""
        context_parts = [goal.title]
        current = goal.parent
        
        while current:
            context_parts.insert(0, current.title)
            current = current.parent
        
        return " → ".join(context_parts)
