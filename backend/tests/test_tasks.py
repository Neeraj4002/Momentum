"""
Tasks API Tests
"""
import pytest
from fastapi import status
from datetime import date


def test_create_task(client, auth_headers):
    """Test creating a task."""
    response = client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Work on backend API",
            "description": "Implement user authentication",
            "scheduled_date": str(date.today()),
            "estimated_minutes": 60
        }
    )
    
    assert response.status_code == status.HTTP_201_CREATED
    data = response.json()
    assert data["title"] == "Work on backend API"
    assert data["is_primary"] is True


def test_get_today_task(client, auth_headers):
    """Test getting today's primary task."""
    # Create today's task
    client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Today's focus",
            "scheduled_date": str(date.today()),
            "is_primary": True
        }
    )
    
    response = client.get("/api/v1/tasks/today", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert data["has_task"] is True
    assert data["task"]["title"] == "Today's focus"


def test_start_timer(client, auth_headers):
    """Test starting a task timer."""
    # Create a task
    create_response = client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Timed task",
            "scheduled_date": str(date.today())
        }
    )
    task_id = create_response.json()["id"]
    
    # Start timer
    response = client.post(f"/api/v1/tasks/{task_id}/start", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["status"] == "in_progress"
    assert response.json()["timer_started_at"] is not None


def test_stop_timer(client, auth_headers):
    """Test stopping a task timer."""
    # Create and start task
    create_response = client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Timed task",
            "scheduled_date": str(date.today())
        }
    )
    task_id = create_response.json()["id"]
    client.post(f"/api/v1/tasks/{task_id}/start", headers=auth_headers)
    
    # Stop timer
    response = client.post(f"/api/v1/tasks/{task_id}/stop", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["timer_started_at"] is None


def test_complete_task(client, auth_headers):
    """Test completing a task."""
    # Create a task
    create_response = client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Complete me",
            "scheduled_date": str(date.today())
        }
    )
    task_id = create_response.json()["id"]
    
    # Complete task
    response = client.post(f"/api/v1/tasks/{task_id}/complete", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["is_completed"] is True
    assert response.json()["status"] == "completed"


def test_skip_task(client, auth_headers):
    """Test skipping a task."""
    # Create a task
    create_response = client.post(
        "/api/v1/tasks/",
        headers=auth_headers,
        json={
            "title": "Skip me",
            "scheduled_date": str(date.today())
        }
    )
    task_id = create_response.json()["id"]
    
    # Skip task
    response = client.post(f"/api/v1/tasks/{task_id}/skip", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    assert response.json()["status"] == "skipped"
