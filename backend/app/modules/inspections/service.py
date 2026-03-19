from __future__ import annotations

"""Business logic for hive inspections."""

from datetime import datetime, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.modules.alerts.service import AlertService
from app.modules.analytics.health_score import analyze_hive_health
from app.modules.apiaries.models import Apiary
from app.modules.hives.models import Hive
from app.modules.inspections.models import Inspection
from app.modules.inspections.schemas import InspectionCreate
from app.modules.treatments.models import Treatment
from app.modules.varroa.models import VarroaReport


class InspectionService:
    """Record inspections and derive simple hive-health alerts."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def create_inspection(self, payload: InspectionCreate, user_id: int) -> Inspection:
        """Create an inspection for a hive owned by the current user."""
        hive = self._get_hive_for_user(payload.hive_id, user_id)
        apiary = self.db.get(Apiary, hive.apiary_id)
        inspection = Inspection(**payload.model_dump())
        self.db.add(inspection)
        self.db.commit()
        self.db.refresh(inspection)

        latest_treatment = self.db.scalar(
            select(Treatment)
            .where(Treatment.hive_id == hive.id)
            .order_by(Treatment.date.desc(), Treatment.id.desc())
        )
        latest_varroa_report = self.db.scalar(
            select(VarroaReport)
            .where(VarroaReport.apiary_id == hive.apiary_id, VarroaReport.user_id == user_id)
            .order_by(VarroaReport.date.desc(), VarroaReport.id.desc())
        )

        inspection_gap_days = max(
            0,
            (
                datetime.now(tz=timezone.utc).date() - inspection.date
            ).days,
        )
        days_since_treatment = None
        if latest_treatment is not None:
            days_since_treatment = max(
                0,
                (inspection.date - latest_treatment.date).days,
            )
        varroa_intensity = 0.0
        if latest_varroa_report is not None and latest_varroa_report.sample_size > 0:
            varroa_intensity = round(
                (latest_varroa_report.mites_count / latest_varroa_report.sample_size) * 100,
                2,
            )

        analysis = analyze_hive_health(
            brood_frames=inspection.brood_frames,
            honey_frames=inspection.honey_frames,
            pollen_frames=inspection.pollen_frames,
            queen_seen=inspection.queen_seen,
            temperament=inspection.temperament,
            varroa_level=varroa_intensity,
            inspection_gap_days=inspection_gap_days,
            days_since_treatment=days_since_treatment,
        )
        self._emit_analysis_alerts(
            hive=hive,
            apiary=apiary,
            analysis=analysis,
        )

        return inspection

    def list_hive_inspections(self, hive_id: int, user_id: int) -> list[Inspection]:
        """List inspections for a hive owned by the current user."""
        self._get_hive_for_user(hive_id, user_id)
        stmt = (
            select(Inspection)
            .where(Inspection.hive_id == hive_id)
            .order_by(Inspection.date.desc(), Inspection.id.desc())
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

    def _emit_analysis_alerts(
        self,
        *,
        hive: Hive,
        apiary: Apiary | None,
        analysis,
    ) -> None:
        alert_service = AlertService(self.db)
        for recommendation in analysis.recommendations:
            alert_service.create_alert(
                alert_type=recommendation.action_key,
                title=recommendation.title,
                description=f"Hive {hive.name} in {apiary.name if apiary else 'apiary'}: {recommendation.description}",
                severity=recommendation.severity,
                latitude=apiary.latitude if apiary else None,
                longitude=apiary.longitude if apiary else None,
            )
