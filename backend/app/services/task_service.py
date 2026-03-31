from uuid import UUID

from fastapi import HTTPException
from sqlalchemy.orm import Session

from app.models.task import Task, TaskStatus
from app.repositories.task_repository import TaskRepository
from app.schemas.task import TaskCreate, TaskRead, TaskUpdate


class TaskService:
    def __init__(self) -> None:
        self.repo = TaskRepository()

    def _to_read(self, task: Task) -> TaskRead:
        blocked_by_title = task.blocked_by.title if task.blocked_by else None
        is_blocked = bool(task.blocked_by and task.blocked_by.status != TaskStatus.DONE)

        return TaskRead(
            id=task.id,
            title=task.title,
            description=task.description,
            due_date=task.due_date,
            status=task.status,
            blocked_by_task_id=task.blocked_by_task_id,
            blocked_by_title=blocked_by_title,
            is_blocked=is_blocked,
            created_at=task.created_at,
            updated_at=task.updated_at,
        )

    def _validate_dependency(
        self,
        db: Session,
        *,
        current_task_id: UUID | None,
        blocked_by_task_id: UUID | None,
    ) -> None:
        if blocked_by_task_id is None:
            return

        if current_task_id is not None and current_task_id == blocked_by_task_id:
            raise HTTPException(status_code=400, detail="A task cannot block itself.")

        blocker = self.repo.get_by_id(db, blocked_by_task_id)
        if blocker is None:
            raise HTTPException(
                status_code=400, detail="Selected blocked task does not exist."
            )

        visited: set[UUID] = set()
        cursor = blocker

        while cursor is not None:
            if cursor.id in visited:
                raise HTTPException(
                    status_code=400, detail="Invalid cyclic dependency detected."
                )

            visited.add(cursor.id)

            if current_task_id is not None and cursor.id == current_task_id:
                raise HTTPException(
                    status_code=400, detail="Cyclic dependency is not allowed."
                )

            if cursor.blocked_by_task_id is None:
                break

            cursor = self.repo.get_by_id(db, cursor.blocked_by_task_id)

    def list_tasks(
        self,
        db: Session,
        *,
        search: str | None = None,
        status: TaskStatus | None = None,
    ) -> list[TaskRead]:
        tasks = self.repo.list_tasks(db, search=search, status=status)
        return [self._to_read(task) for task in tasks]

    def get_task(self, db: Session, task_id: UUID) -> TaskRead:
        task = self.repo.get_by_id(db, task_id)
        if task is None:
            raise HTTPException(status_code=404, detail="Task not found.")
        return self._to_read(task)

    def create_task(self, db: Session, payload: TaskCreate) -> TaskRead:
        self._validate_dependency(
            db,
            current_task_id=None,
            blocked_by_task_id=payload.blocked_by_task_id,
        )

        task = Task(
            title=payload.title.strip(),
            description=payload.description.strip(),
            due_date=payload.due_date,
            status=payload.status,
            blocked_by_task_id=payload.blocked_by_task_id,
        )
        created = self.repo.create(db, task)
        return self._to_read(created)

    def update_task(self, db: Session, task_id: UUID, payload: TaskUpdate) -> TaskRead:
        task = self.repo.get_by_id(db, task_id)
        if task is None:
            raise HTTPException(status_code=404, detail="Task not found.")

        self._validate_dependency(
            db,
            current_task_id=task_id,
            blocked_by_task_id=payload.blocked_by_task_id,
        )

        task.title = payload.title.strip()
        task.description = payload.description.strip()
        task.due_date = payload.due_date
        task.status = payload.status
        task.blocked_by_task_id = payload.blocked_by_task_id

        updated = self.repo.update(db, task)
        return self._to_read(updated)

    def delete_task(self, db: Session, task_id: UUID) -> None:
        task = self.repo.get_by_id(db, task_id)
        if task is None:
            raise HTTPException(status_code=404, detail="Task not found.")
        self.repo.delete(db, task)
