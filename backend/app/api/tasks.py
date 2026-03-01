"""
Tasks API Routes
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import Optional
from datetime import date, timedelta

from app.database import get_db
from app.models.user import User
from app.models.task import Task, TaskStatus
from app.models.goal import GoalType
from app.schemas.task import (
    TaskCreate, TaskUpdate, TaskResponse, TaskListResponse,
    TodayTaskResponse, TaskComplete, TimerAction
)
from app.services.tasks import TaskService
from app.services.goals import GoalService
from app.services.progress import ProgressService
from app.utils.dependencies import get_current_active_user

router = APIRouter()


@router.get("/today", response_model=TodayTaskResponse)
async def get_today_task(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get today's primary task.
    
    This is the main endpoint for the daily view.
    Returns the single task the user should focus on.
    """
    task_service = TaskService(db)
    
    task = task_service.get_today_task(current_user.id)
    
    if task:
        return TodayTaskResponse(
            task=_task_to_response(task),
            has_task=True,
            message="Focus on this today.",
            daily_commitment_minutes=current_user.daily_commitment_minutes
        )
    else:
        return TodayTaskResponse(
            task=None,
            has_task=False,
            message="No task scheduled for today. Set up your weekly goal to generate tasks.",
            daily_commitment_minutes=current_user.daily_commitment_minutes
        )


@router.post("/", response_model=TaskResponse, status_code=status.HTTP_201_CREATED)
async def create_task(
    task_data: TaskCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Create a new task.
    
    Tasks should typically be generated from weekly goals,
    but can also be created manually.
    """
    task_service = TaskService(db)
    
    task = task_service.create_task(current_user, task_data)
    return _task_to_response(task)


@router.get("/", response_model=TaskListResponse)
async def list_tasks(
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    status: Optional[TaskStatus] = None,
    goal_id: Optional[int] = None,
    include_completed: bool = True,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    List tasks with optional filters.
    """
    task_service = TaskService(db)
    
    tasks = task_service.get_tasks(
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
        status=status,
        goal_id=goal_id,
        include_completed=include_completed
    )
    
    return TaskListResponse(
        tasks=[_task_to_response(t) for t in tasks],
        total=len(tasks)
    )


@router.get("/week")
async def get_week_tasks(
    week_start: Optional[date] = None,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get all tasks for a week.
    
    Useful for weekly planning view.
    """
    task_service = TaskService(db)
    
    tasks = task_service.get_week_tasks(current_user.id, week_start)
    
    # Group by date
    tasks_by_date = {}
    for task in tasks:
        date_key = task.scheduled_date.isoformat()
        if date_key not in tasks_by_date:
            tasks_by_date[date_key] = []
        tasks_by_date[date_key].append(_task_to_response(task))
    
    return {
        "tasks_by_date": tasks_by_date,
        "total_tasks": len(tasks),
        "completed_tasks": sum(1 for t in tasks if t.is_completed)
    }


@router.post("/generate-from-goal/{goal_id}")
async def generate_tasks_from_goal(
    goal_id: int,
    days: int = Query(default=5, ge=1, le=7),
    start_date: Optional[date] = None,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Generate daily tasks from a weekly goal.
    
    This is the primary way tasks are created in Trajectory.
    """
    goal_service = GoalService(db)
    task_service = TaskService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    if goal.goal_type != GoalType.WEEKLY:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Can only generate tasks from weekly goals"
        )
    
    tasks = task_service.generate_tasks_from_weekly_goal(
        user=current_user,
        goal=goal,
        days=days,
        start_date=start_date
    )
    
    return {
        "message": f"Created {len(tasks)} tasks",
        "tasks": [_task_to_response(t) for t in tasks]
    }


@router.get("/{task_id}", response_model=TaskResponse)
async def get_task(
    task_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get a specific task by ID.
    """
    task_service = TaskService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    return _task_to_response(task)


@router.put("/{task_id}", response_model=TaskResponse)
async def update_task(
    task_id: int,
    update_data: TaskUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Update a task.
    """
    task_service = TaskService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    updated_task = task_service.update_task(task, update_data)
    return _task_to_response(updated_task)


@router.post("/{task_id}/start", response_model=TaskResponse)
async def start_task_timer(
    task_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Start the timer for a task.
    """
    task_service = TaskService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    try:
        updated_task = task_service.start_timer(task)
        return _task_to_response(updated_task)
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{task_id}/stop", response_model=TaskResponse)
async def stop_task_timer(
    task_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Stop the timer for a task without completing.
    """
    task_service = TaskService(db)
    progress_service = ProgressService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    try:
        updated_task = task_service.stop_timer(task, complete=False)
        
        # Record timer activity for streak
        progress_service.record_timer_activity(current_user, task)
        
        return _task_to_response(updated_task)
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.post("/{task_id}/complete", response_model=TaskResponse)
async def complete_task(
    task_id: int,
    complete_data: TaskComplete = TaskComplete(),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Mark task as completed.
    
    Can specify partial completion if not fully done.
    """
    task_service = TaskService(db)
    progress_service = ProgressService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    completed_task = task_service.complete_task(task, partial=complete_data.partial)
    
    # Update streak
    progress_service.update_streak(current_user)
    
    return _task_to_response(completed_task)


@router.post("/{task_id}/skip", response_model=TaskResponse)
async def skip_task(
    task_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Skip a task.
    
    Use when you intentionally decide not to work on this task.
    """
    task_service = TaskService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    skipped_task = task_service.skip_task(task)
    return _task_to_response(skipped_task)


@router.delete("/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_task(
    task_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Delete a task.
    """
    task_service = TaskService(db)
    
    task = task_service.get_task(task_id, current_user.id)
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    task_service.delete_task(task)
    return None


def _task_to_response(task: Task) -> TaskResponse:
    """Convert Task model to response schema."""
    return TaskResponse(
        id=task.id,
        user_id=task.user_id,
        goal_id=task.goal_id,
        title=task.title,
        description=task.description,
        why_context=task.why_context,
        scheduled_date=task.scheduled_date,
        is_primary=task.is_primary,
        estimated_minutes=task.estimated_minutes,
        actual_minutes=task.actual_minutes,
        status=task.status,
        is_completed=task.is_completed,
        completed_at=task.completed_at,
        timer_started_at=task.timer_started_at,
        created_at=task.created_at,
        updated_at=task.updated_at,
        time_remaining_minutes=task.time_remaining_minutes,
        goal_title=task.goal.title if task.goal else None
    )
