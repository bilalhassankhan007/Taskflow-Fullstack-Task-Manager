from app.main import app
from fastapi.testclient import TestClient

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_create_and_delete_task():
    payload = {
        "title": "Pytest Task",
        "description": "Created from pytest",
        "due_date": "2026-04-05",
        "status": "TO_DO",
        "blocked_by_task_id": None,
    }

    create_response = client.post("/api/v1/tasks", json=payload)
    assert create_response.status_code == 201

    created_task = create_response.json()
    assert created_task["title"] == payload["title"]
    assert created_task["description"] == payload["description"]
    assert created_task["status"] == payload["status"]
    assert created_task["is_blocked"] is False

    task_id = created_task["id"]

    delete_response = client.delete(f"/api/v1/tasks/{task_id}")
    assert delete_response.status_code == 204
