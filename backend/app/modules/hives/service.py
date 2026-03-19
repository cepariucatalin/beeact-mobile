from __future__ import annotations

"""Business logic for hive management."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import ForbiddenException, NotFoundException
from app.modules.apiaries.models import Apiary
from app.modules.hives.models import Hive
from app.modules.hives.schemas import HiveCreate


class HiveService:
    """Handle hive CRUD while enforcing apiary ownership."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def list_hives(self, user_id: int, apiary_id: int | None = None) -> list[Hive]:
        """Return hives visible to the authenticated user."""
        stmt = (
            select(Hive)
            .join(Apiary, Hive.apiary_id == Apiary.id)
            .where(Apiary.user_id == user_id)
            .order_by(Hive.created_at.desc())
        )
        if apiary_id is not None:
            stmt = stmt.where(Hive.apiary_id == apiary_id)
        return list(self.db.scalars(stmt))

    def create_hive(self, payload: HiveCreate, user_id: int) -> Hive:
        """Create a hive only inside an apiary owned by the user."""
        apiary = self.db.get(Apiary, payload.apiary_id)
        if apiary is None:
            raise NotFoundException("Apiary not found")
        if apiary.user_id != user_id:
            raise ForbiddenException("You do not have access to this apiary")
        hive = Hive(**payload.model_dump())
        self.db.add(hive)
        self.db.commit()
        self.db.refresh(hive)
        return hive

    def get_hive(self, hive_id: int, user_id: int) -> Hive:
        """Return one hive if it belongs to the authenticated user."""
        stmt = (
            select(Hive)
            .join(Apiary, Hive.apiary_id == Apiary.id)
            .where(Hive.id == hive_id, Apiary.user_id == user_id)
        )
        hive = self.db.scalar(stmt)
        if hive is None:
            raise NotFoundException("Hive not found")
        return hive

    def delete_hive(self, hive_id: int, user_id: int) -> None:
        """Delete one hive if it belongs to the authenticated user."""
        hive = self.get_hive(hive_id, user_id=user_id)
        self.db.delete(hive)
        self.db.commit()
