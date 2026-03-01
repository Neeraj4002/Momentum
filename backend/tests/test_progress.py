"""
Progress API Tests
"""
import pytest
from fastapi import status


def test_get_streak(client, auth_headers):
    """Test getting streak information."""
    response = client.get("/api/v1/progress/streak", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert "current_streak" in data
    assert "best_streak" in data


def test_create_checkin(client, auth_headers):
    """Test creating a check-in."""
    response = client.post(
        "/api/v1/progress/checkin",
        headers=auth_headers,
        json={
            "response": "yes",
            "notes": "Great day of work!"
        }
    )
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert data["response"] == "yes"
    assert data["counts_for_streak"] is True


def test_checkin_updates_streak(client, auth_headers):
    """Test that check-in updates streak."""
    # Get initial streak
    initial = client.get("/api/v1/progress/streak", headers=auth_headers).json()
    
    # Create positive check-in
    client.post(
        "/api/v1/progress/checkin",
        headers=auth_headers,
        json={"response": "yes"}
    )
    
    # Get updated streak
    updated = client.get("/api/v1/progress/streak", headers=auth_headers).json()
    
    assert updated["current_streak"] >= initial["current_streak"]


def test_get_progress_stats(client, auth_headers):
    """Test getting progress statistics."""
    response = client.get("/api/v1/progress/stats", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert "current_streak" in data
    assert "task_completion_rate" in data
    assert "total_minutes_today" in data


def test_get_today_status(client, auth_headers):
    """Test getting today's status."""
    response = client.get("/api/v1/progress/today", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert "has_checked_in" in data
    assert "current_streak" in data


def test_get_daily_insight(client, auth_headers):
    """Test getting daily insight."""
    response = client.get("/api/v1/progress/daily-insight", headers=auth_headers)
    
    assert response.status_code == status.HTTP_200_OK
    data = response.json()
    assert "message" in data
    assert "encouragement" in data
