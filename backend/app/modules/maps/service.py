"""Service layer for map-focused aggregated responses."""

from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.modules.apiaries.models import Apiary
from app.modules.varroa.models import VarroaReport


class ApiaryMapPoint(BaseModel):
    id: int
    name: str
    latitude: float
    longitude: float


class VarroaMapSummaryPoint(BaseModel):
    latitude: float
    longitude: float
    varroa_intensity: float


class MapsService:
    """Produce lightweight map payloads for apiaries and varroa data."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def get_apiary_map(self, user_id: int) -> list[ApiaryMapPoint]:
        """Return map points for apiaries owned by the current user."""
        stmt = select(Apiary).where(Apiary.user_id == user_id).order_by(Apiary.created_at.desc())
        apiaries = list(self.db.scalars(stmt))
        return [
            ApiaryMapPoint(
                id=apiary.id,
                name=apiary.name,
                latitude=apiary.latitude,
                longitude=apiary.longitude,
            )
            for apiary in apiaries
        ]

    def get_varroa_map(self, user_id: int) -> list[VarroaMapSummaryPoint]:
        """Return map points for varroa reports owned by the current user."""
        stmt = (
            select(VarroaReport)
            .join(Apiary, VarroaReport.apiary_id == Apiary.id)
            .where(Apiary.user_id == user_id)
            .order_by(VarroaReport.date.desc(), VarroaReport.id.desc())
        )
        reports = list(self.db.scalars(stmt))
        return [
            VarroaMapSummaryPoint(
                latitude=report.latitude,
                longitude=report.longitude,
                varroa_intensity=round((report.mites_count / report.sample_size) * 100, 2),
            )
            for report in reports
            if report.sample_size > 0
        ]
