from datetime import date, datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field

from app.models.task import TaskStatus


class TaskBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=150)
    description: str = Field(..., min_length=1, max_length=5000)
    due_date: date
    status: TaskStatus
    blocked_by_task_id: UUID | None = None


class TaskCreate(TaskBase):
    pass


class TaskUpdate(TaskBase):
    pass


class TaskRead(BaseModel):
    id: UUID
    title: str
    description: str
    due_date: date
    status: TaskStatus
    blocked_by_task_id: UUID | None
    blocked_by_title: str | None
    is_blocked: bool
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
