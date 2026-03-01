"""
Goals API Routes
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import Optional, List

from app.database import get_db
from app.models.user import User
from app.models.goal import Goal, GoalType, LifeArea
from app.schemas.goal import GoalCreate, GoalUpdate, GoalResponse, GoalListResponse
from app.services.goals import GoalService
from app.utils.dependencies import get_current_active_user

router = APIRouter()


@router.post("/", response_model=GoalResponse, status_code=status.HTTP_201_CREATED)
async def create_goal(
    goal_data: GoalCreate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Create a new goal.
    
    Goals can be:
    - Long-term (5-10 year vision)
    - Yearly (annual objectives)
    - Monthly (monthly focus)
    - Weekly (weekly goals that generate tasks)
    """
    goal_service = GoalService(db)
    
    try:
        goal = goal_service.create_goal(current_user, goal_data)
        return _goal_to_response(goal)
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.get("/", response_model=GoalListResponse)
async def list_goals(
    goal_type: Optional[GoalType] = None,
    life_area: Optional[LifeArea] = None,
    is_active: Optional[bool] = True,
    parent_id: Optional[int] = None,
    year: Optional[int] = None,
    month: Optional[int] = None,
    week: Optional[int] = None,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    List goals with optional filters.
    """
    goal_service = GoalService(db)
    
    goals = goal_service.get_goals(
        user_id=current_user.id,
        goal_type=goal_type,
        life_area=life_area,
        is_active=is_active,
        parent_id=parent_id,
        year=year,
        month=month,
        week=week
    )
    
    return GoalListResponse(
        goals=[_goal_to_response(g) for g in goals],
        total=len(goals)
    )


@router.get("/hierarchy")
async def get_goal_hierarchy(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get complete goal hierarchy for the user.
    
    Returns nested structure: Long-term → Yearly → Monthly → Weekly
    """
    goal_service = GoalService(db)
    
    # Get all goals organized by type
    all_goals = goal_service.get_goals(user_id=current_user.id, is_active=True)
    
    # Build hierarchy
    hierarchy = []
    goal_map = {g.id: g for g in all_goals}
    
    for goal in all_goals:
        if goal.goal_type == GoalType.LONG_TERM:
            hierarchy.append(_build_goal_tree(goal, goal_map))
    
    return {"hierarchy": hierarchy}


@router.get("/current")
async def get_current_goals(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get current active goals (this month's focus and this week's goals).
    """
    goal_service = GoalService(db)
    
    monthly_goals = goal_service.get_current_monthly_goals(current_user.id)
    weekly_goals = goal_service.get_current_weekly_goals(current_user.id)
    
    return {
        "monthly_goals": [_goal_to_response(g) for g in monthly_goals],
        "weekly_goals": [_goal_to_response(g) for g in weekly_goals]
    }


@router.get("/{goal_id}", response_model=GoalResponse)
async def get_goal(
    goal_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get a specific goal by ID.
    """
    goal_service = GoalService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    return _goal_to_response(goal)


@router.get("/{goal_id}/context")
async def get_goal_with_context(
    goal_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Get a goal with its full parent chain (for "why" context).
    """
    goal_service = GoalService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    context = goal_service.get_goal_with_context(goal)
    
    return {
        "goal": _goal_to_response(context["goal"]),
        "ancestors": [_goal_to_response(g) for g in context["ancestors"]],
        "why_context": context["why_context"]
    }


@router.put("/{goal_id}", response_model=GoalResponse)
async def update_goal(
    goal_id: int,
    update_data: GoalUpdate,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Update a goal.
    """
    goal_service = GoalService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    updated_goal = goal_service.update_goal(goal, update_data)
    return _goal_to_response(updated_goal)


@router.post("/{goal_id}/complete", response_model=GoalResponse)
async def complete_goal(
    goal_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Mark a goal as completed.
    """
    goal_service = GoalService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    completed_goal = goal_service.complete_goal(goal)
    return _goal_to_response(completed_goal)


@router.delete("/{goal_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_goal(
    goal_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Delete a goal.
    
    Warning: This will also delete all child goals and related tasks.
    """
    goal_service = GoalService(db)
    
    goal = goal_service.get_goal(goal_id, current_user.id)
    if not goal:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Goal not found"
        )
    
    goal_service.delete_goal(goal)
    return None


def _goal_to_response(goal: Goal) -> GoalResponse:
    """Convert Goal model to response schema."""
    return GoalResponse(
        id=goal.id,
        user_id=goal.user_id,
        goal_type=goal.goal_type,
        parent_id=goal.parent_id,
        title=goal.title,
        description=goal.description,
        life_area=goal.life_area,
        year=goal.year,
        month=goal.month,
        week=goal.week,
        is_active=goal.is_active,
        is_completed=goal.is_completed,
        completed_at=goal.completed_at,
        display_order=goal.display_order,
        created_at=goal.created_at,
        updated_at=goal.updated_at,
        progress_percentage=goal.progress_percentage,
        children_count=len(goal.children) if goal.children else 0
    )


def _build_goal_tree(goal: Goal, goal_map: dict) -> dict:
    """Build nested goal tree structure."""
    children = [g for g in goal_map.values() if g.parent_id == goal.id]
    
    return {
        "id": goal.id,
        "goal_type": goal.goal_type,
        "title": goal.title,
        "description": goal.description,
        "life_area": goal.life_area,
        "is_completed": goal.is_completed,
        "progress_percentage": goal.progress_percentage,
        "children": [_build_goal_tree(c, goal_map) for c in children]
    }
