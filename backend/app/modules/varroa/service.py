"""Business logic for varroa reporting and heatmap generation."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import ForbiddenException, NotFoundException
from app.modules.alerts.service import AlertService
from app.modules.apiaries.models import Apiary
from app.modules.varroa.models import VarroaReport
from app.modules.varroa.schemas import VarroaMapPoint, VarroaReportCreate


class VarroaService:
    """Store varroa reports and compute derived spatial intensity data."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def create_report(self, payload: VarroaReportCreate, user_id: int = 1) -> VarroaReport:
        """Create a varroa report for an apiary owned by the user."""
        apiary = self.db.get(Apiary, payload.apiary_id)
        if apiary is None:
            raise NotFoundException("Apiary not found")
        if apiary.user_id != user_id:
            raise ForbiddenException("You do not have access to this apiary")
        report = VarroaReport(user_id=user_id, **payload.model_dump())
        self.db.add(report)
        self.db.commit()
        self.db.refresh(report)

        intensity = self._calculate_intensity(report.mites_count, report.sample_size)
        if intensity >= 8:
            AlertService(self.db).create_alert(
                alert_type="treat_now",
                title="Treat now",
                description=f"Apiary {report.apiary_id} reported varroa pressure at {intensity}%, so treatment should be reviewed immediately.",
                latitude=report.latitude,
                longitude=report.longitude,
                severity="high",
            )
        elif intensity >= 4:
            AlertService(self.db).create_alert(
                alert_type="varroa_watch",
                title="Varroa watchlist",
                description=f"Apiary {report.apiary_id} reported varroa pressure at {intensity}%, so close monitoring is recommended.",
                latitude=report.latitude,
                longitude=report.longitude,
                severity="medium",
            )

        return report

    def get_heatmap(self, user_id: int) -> list[VarroaMapPoint]:
        """Return heatmap-ready points for the authenticated user's data."""
        stmt = (
            select(VarroaReport)
            .join(Apiary, VarroaReport.apiary_id == Apiary.id)
            .where(Apiary.user_id == user_id)
            .order_by(VarroaReport.date.desc(), VarroaReport.id.desc())
        )
        reports = list(self.db.scalars(stmt))
        return [
            VarroaMapPoint(
                latitude=report.latitude,
                longitude=report.longitude,
                varroa_intensity=self._calculate_intensity(
                    report.mites_count,
                    report.sample_size,
                ),
            )
            for report in reports
        ]

    @staticmethod
    def _calculate_intensity(mites_count: int, sample_size: int) -> float:
        """Convert raw mites/sample values into a percentage intensity."""
        if sample_size <= 0:
            return 0.0
        return round((mites_count / sample_size) * 100, 2)
