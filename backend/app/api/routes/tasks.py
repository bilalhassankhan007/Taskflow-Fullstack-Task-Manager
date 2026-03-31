from uuid import UUID

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.models.task import TaskStatus
from app.schemas.task import TaskCreate, TaskRead, TaskUpdate
from app.services.task_service import TaskService

router = APIRouter(prefix="/api/v1/tasks", tags=["Tasks"])
service = TaskService()


@router.get("", response_model=list[TaskRead])
def list_tasks(
    search: str | None = Query(default=None),
    status_filter: TaskStatus | None = Query(default=None),
    db: Session = Depends(get_db),
) -> list[TaskRead]:
    return service.list_tasks(db, search=search, status=status_filter)


@router.get("/{task_id}", response_model=TaskRead)
def get_task(task_id: UUID, db: Session = Depends(get_db)) -> TaskRead:
    return service.get_task(db, task_id)


@router.post("", response_model=TaskRead, status_code=status.HTTP_201_CREATED)
def create_task(payload: TaskCreate, db: Session = Depends(get_db)) -> TaskRead:
    return service.create_task(db, payload)


@router.put("/{task_id}", response_model=TaskRead)
def update_task(
    task_id: UUID, payload: TaskUpdate, db: Session = Depends(get_db)
) -> TaskRead:
    return service.update_task(db, task_id, payload)


@router.delete("/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(task_id: UUID, db: Session = Depends(get_db)) -> Response:
    service.delete_task(db, task_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
