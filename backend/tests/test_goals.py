"""
Goals API Tests
"""
import pytest
from fastapi import status


def test_create_goal(client, auth_headers):
    """Test creating a goal."""
    response = client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "long_term",
            "title": "Become a senior developer",
            "description": "Advance my career in software engineering",
            "life_area": "career"
        }
    )
    
    assert response.status_code == status.HTTP_201_CREATED
    data = response.json()
    assert data["title"] == "Become a senior developer"
    assert data["goal_type"] == "long_term"


def test_list_goals(client, auth_headers):
    """Test listing goals."""
    # Create a goal first
    client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "yearly",
            "title": "Learn Python advanced topics",
            "life_area": "skills"
        }
    )
    
    response = client.get("/api/v1/goals/", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert data["total"] >= 1
    assert len(data["goals"]) >= 1


def test_get_goal_by_id(client, auth_headers):
    """Test getting a specific goal."""
    # Create a goal
    create_response = client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "monthly",
            "title": "Complete FastAPI project",
            "year": 2026,
            "month": 1
        }
    )
    goal_id = create_response.json()["id"]
    
    # Get the goal
    response = client.get(f"/api/v1/goals/{goal_id}", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["title"] == "Complete FastAPI project"


def test_update_goal(client, auth_headers):
    """Test updating a goal."""
    # Create a goal
    create_response = client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "weekly",
            "title": "Original title",
            "year": 2026,
            "week": 4
        }
    )
    goal_id = create_response.json()["id"]
    
    # Update the goal
    response = client.put(
        f"/api/v1/goals/{goal_id}",
        headers=auth_headers,
        json={"title": "Updated title"}
    )
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["title"] == "Updated title"


def test_complete_goal(client, auth_headers):
    """Test marking goal as completed."""
    # Create a goal
    create_response = client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "weekly",
            "title": "Finish tests"
        }
    )
    goal_id = create_response.json()["id"]
    
    # Complete the goal
    response = client.post(f"/api/v1/goals/{goal_id}/complete", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["is_completed"] is True


def test_delete_goal(client, auth_headers):
    """Test deleting a goal."""
    # Create a goal
    create_response = client.post(
        "/api/v1/goals/",
        headers=auth_headers,
        json={
            "goal_type": "monthly",
            "title": "To be deleted"
        }
    )
    goal_id = create_response.json()["id"]
    
    # Delete the goal
    response = client.delete(f"/api/v1/goals/{goal_id}", headers=auth_headers)
    
    assert response.status_code == status.HTTP_204_NO_CONTENT
    
    # Verify it's gone
    get_response = client.get(f"/api/v1/goals/{goal_id}", headers=auth_headers)
    assert get_response.status_code == status.HTTP_404_NOT_FOUND
