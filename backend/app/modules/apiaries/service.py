from __future__ import annotations

"""Business logic for apiary management."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import ForbiddenException, NotFoundException
from app.modules.apiaries.models import Apiary
from app.modules.apiaries.schemas import ApiaryCreate


class ApiaryService:
    """Create, list, fetch, and delete apiaries owned by a user."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def list_apiaries(self, user_id: int | None = None) -> list[Apiary]:
        """Return apiaries, optionally filtered by owner."""
        stmt = select(Apiary).order_by(Apiary.created_at.desc())
        if user_id is not None:
            stmt = stmt.where(Apiary.user_id == user_id)
        return list(self.db.scalars(stmt))

    def create_apiary(self, payload: ApiaryCreate, user_id: int = 1) -> Apiary:
        """Create a new apiary attached to the provided user."""
        apiary = Apiary(user_id=user_id, **payload.model_dump())
        self.db.add(apiary)
        self.db.commit()
        self.db.refresh(apiary)
        return apiary

    def get_apiary(self, apiary_id: int, user_id: int | None = None) -> Apiary:
        """Return an apiary and enforce ownership when a user id is provided."""
        apiary = self.db.get(Apiary, apiary_id)
        if apiary is None:
            raise NotFoundException("Apiary not found")
        if user_id is not None and apiary.user_id != user_id:
            raise ForbiddenException("You do not have access to this apiary")
        return apiary

    def delete_apiary(self, apiary_id: int, user_id: int) -> None:
        """Delete an apiary owned by the provided user."""
        apiary = self.get_apiary(apiary_id, user_id=user_id)
        self.db.delete(apiary)
        self.db.commit()
