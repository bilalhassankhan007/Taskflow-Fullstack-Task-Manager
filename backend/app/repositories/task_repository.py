from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.orm import Session, joinedload

from app.models.task import Task, TaskStatus


class TaskRepository:
    def list_tasks(
        self,
        db: Session,
        *,
        search: str | None = None,
        status: TaskStatus | None = None,
    ) -> list[Task]:
        stmt = (
            select(Task)
            .options(joinedload(Task.blocked_by))
            .order_by(Task.due_date.asc(), Task.created_at.desc())
        )

        if search:
            stmt = stmt.where(func.lower(Task.title).like(f"%{search.lower()}%"))

        if status:
            stmt = stmt.where(Task.status == status)

        return list(db.execute(stmt).scalars().unique().all())

    def get_by_id(self, db: Session, task_id: UUID) -> Task | None:
        stmt = (
            select(Task).options(joinedload(Task.blocked_by)).where(Task.id == task_id)
        )
        return db.execute(stmt).scalars().unique().one_or_none()

    def create(self, db: Session, task: Task) -> Task:
        db.add(task)
        db.commit()
        return self.get_by_id(db, task.id)  # type: ignore[arg-type]

    def update(self, db: Session, task: Task) -> Task:
        db.add(task)
        db.commit()
        return self.get_by_id(db, task.id)  # type: ignore[arg-type]

    def delete(self, db: Session, task: Task) -> None:
        db.delete(task)
        db.commit()
