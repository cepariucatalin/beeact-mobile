"""Business logic for hive treatments."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.modules.apiaries.models import Apiary
from app.modules.hives.models import Hive
from app.modules.treatments.models import Treatment
from app.modules.treatments.schemas import TreatmentCreate


class TreatmentService:
    """Create and list treatments for user-owned hives."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def create_treatment(self, payload: TreatmentCreate, user_id: int) -> Treatment:
        """Create a treatment for a hive owned by the current user."""
        self._get_hive_for_user(payload.hive_id, user_id)
        treatment = Treatment(**payload.model_dump())
        self.db.add(treatment)
        self.db.commit()
        self.db.refresh(treatment)
        return treatment

    def list_hive_treatments(self, hive_id: int, user_id: int) -> list[Treatment]:
        """List treatments for a hive owned by the current user."""
        self._get_hive_for_user(hive_id, user_id)
        stmt = (
            select(Treatment)
            .where(Treatment.hive_id == hive_id)
            .order_by(Treatment.date.desc(), Treatment.id.desc())
        )
        return list(self.db.scalars(stmt))

    def _get_hive_for_user(self, hive_id: int, user_id: int) -> Hive:
        """Load one hive and ensure it belongs to the current user."""
        stmt = (
            select(Hive)
            .join(Apiary, Hive.apiary_id == Apiary.id)
            .where(Hive.id == hive_id, Apiary.user_id == user_id)
        )
        hive = self.db.scalar(stmt)
        if hive is None:
            raise NotFoundException("Hive not found")
        return hive
