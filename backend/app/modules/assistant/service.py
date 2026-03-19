from __future__ import annotations

"""Business logic for BeeACT's field assistant."""

from datetime import datetime, timezone
import re
from typing import Any

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.integrations.openai_service import OpenAIService
from app.modules.alerts.models import Alert
from app.modules.analytics.health_score import calculate_hive_health_score
from app.modules.apiaries.models import Apiary
from app.modules.hives.models import Hive
from app.modules.inspections.models import Inspection
from app.modules.treatments.models import Treatment
from app.modules.varroa.models import VarroaReport


class AssistantService:
    """Create contextual answers for a specific hive."""

    def __init__(self, db: Session) -> None:
        self.db = db
        self._openai_service = OpenAIService()

    def ask_hive_question(
        self,
        *,
        hive_id: int,
        user_id: int,
        question: str,
        locale: str,
    ) -> dict[str, str]:
        hive = self._get_hive_for_user(hive_id=hive_id, user_id=user_id)
        apiary = self.db.get(Apiary, hive.apiary_id)
        inspections = list(
            self.db.scalars(
                select(Inspection)
                .where(Inspection.hive_id == hive.id)
                .order_by(Inspection.date.desc(), Inspection.id.desc())
            )
        )
        treatments = list(
            self.db.scalars(
                select(Treatment)
                .where(Treatment.hive_id == hive.id)
                .order_by(Treatment.date.desc(), Treatment.id.desc())
            )
        )
        alerts = list(
            self.db.scalars(
                select(Alert).order_by(Alert.created_at.desc(), Alert.id.desc()).limit(5)
            )
        )

        context = self._build_context(
            hive=hive,
            apiary=apiary,
            inspections=inspections,
            treatments=treatments,
            alerts=alerts,
        )
        ai_reply = self._openai_service.generate_field_assistant_reply(
            context=context,
            question=question,
            locale=locale,
        )
        if ai_reply is not None:
            return {
                "summary": str(ai_reply.get("summary", "")),
                "risk_level": str(ai_reply.get("risk_level", "medium")),
                "next_action": str(ai_reply.get("next_action", "")),
                "rationale": str(ai_reply.get("rationale", "")),
                "source": "openai",
            }

        return self._heuristic_reply(
            hive=hive,
            inspections=inspections,
            treatments=treatments,
            question=question,
            locale=locale,
        )

    def ask_operations_copilot(
        self,
        *,
        user_id: int,
        locale: str,
    ) -> dict[str, Any]:
        apiaries = list(
            self.db.scalars(
                select(Apiary)
                .where(Apiary.user_id == user_id)
                .order_by(Apiary.name.asc(), Apiary.id.asc())
            )
        )
        if not apiaries:
            is_ro = locale.lower().startswith("ro")
            return {
                "overview": (
                    "Nu exista stupine in cont, deci BeeACT nu are context operational de sintetizat."
                    if is_ro
                    else "There are no apiaries in the account, so BeeACT has no operational context to summarize."
                ),
                "focus_area": "Create first apiary" if not is_ro else "Creeaza prima stupina",
                "priorities": [
                    "Create an apiary and add hives" if not is_ro else "Creeaza o stupina si adauga stupi"
                ],
                "rationale": (
                    "Operational Copilot needs apiaries, hives, inspections, and alerts to prioritize work."
                    if not is_ro
                    else "Operational Copilot are nevoie de stupine, stupi, inspectii si alerte pentru a prioritiza munca."
                ),
                "source": "heuristic",
            }

        apiary_ids = [apiary.id for apiary in apiaries]
        hives = list(
            self.db.scalars(
                select(Hive)
                .where(Hive.apiary_id.in_(apiary_ids))
                .order_by(Hive.apiary_id.asc(), Hive.name.asc())
            )
        )
        inspections_by_hive = {
            hive.id: list(
                self.db.scalars(
                    select(Inspection)
                    .where(Inspection.hive_id == hive.id)
                    .order_by(Inspection.date.desc(), Inspection.id.desc())
                )
            )
            for hive in hives
        }
        alerts = list(self.db.scalars(select(Alert).order_by(Alert.created_at.desc(), Alert.id.desc()).limit(12)))
        varroa_reports = list(
            self.db.scalars(
                select(VarroaReport)
                .where(VarroaReport.user_id == user_id, VarroaReport.apiary_id.in_(apiary_ids))
                .order_by(VarroaReport.date.desc(), VarroaReport.id.desc())
            )
        )

        context = self._build_operations_context(
            apiaries=apiaries,
            hives=hives,
            inspections_by_hive=inspections_by_hive,
            alerts=alerts,
            varroa_reports=varroa_reports,
        )
        ai_reply = self._openai_service.generate_operations_copilot_reply(
            context=context,
            locale=locale,
        )
        if ai_reply is not None:
            return {
                "overview": str(ai_reply.get("overview", "")),
                "focus_area": str(ai_reply.get("focus_area", "")),
                "priorities": [
                    str(item)
                    for item in ai_reply.get("priorities", [])
                    if isinstance(item, str) and item.strip()
                ][:3],
                "rationale": str(ai_reply.get("rationale", "")),
                "source": "openai",
            }

        return self._heuristic_operations_reply(context=context, locale=locale)

    def draft_inspection_from_notes(
        self,
        *,
        hive_id: int,
        user_id: int,
        notes: str,
        locale: str,
    ) -> dict[str, Any]:
        hive = self._get_hive_for_user(hive_id=hive_id, user_id=user_id)
        apiary = self.db.get(Apiary, hive.apiary_id)
        inspections = list(
            self.db.scalars(
                select(Inspection)
                .where(Inspection.hive_id == hive.id)
                .order_by(Inspection.date.desc(), Inspection.id.desc())
            )
        )
        treatments = list(
            self.db.scalars(
                select(Treatment)
                .where(Treatment.hive_id == hive.id)
                .order_by(Treatment.date.desc(), Treatment.id.desc())
            )
        )
        context = self._build_context(
            hive=hive,
            apiary=apiary,
            inspections=inspections,
            treatments=treatments,
            alerts=[],
        )
        ai_reply = self._openai_service.generate_inspection_draft(
            context=context,
            notes=notes,
            locale=locale,
        )
        if ai_reply is not None:
            return {
                "queen_seen": bool(ai_reply.get("queen_seen", False)),
                "brood_frames": self._bounded_frames(ai_reply.get("brood_frames", 0)),
                "honey_frames": self._bounded_frames(ai_reply.get("honey_frames", 0)),
                "pollen_frames": self._bounded_frames(ai_reply.get("pollen_frames", 0)),
                "temperament": str(ai_reply.get("temperament", "")).strip() or None,
                "notes": str(ai_reply.get("notes", "")).strip() or notes.strip(),
                "summary": str(ai_reply.get("summary", "")).strip() or notes.strip(),
                "source": "openai",
            }

        return self._heuristic_inspection_draft(notes=notes, locale=locale)

    def _build_context(
        self,
        *,
        hive: Hive,
        apiary: Apiary | None,
        inspections: list[Inspection],
        treatments: list[Treatment],
        alerts: list[Alert],
    ) -> dict[str, Any]:
        latest_inspection = inspections[0] if inspections else None
        latest_treatment = treatments[0] if treatments else None
        inspection_gap_days = None
        health_score = None
        if latest_inspection is not None:
            inspection_gap_days = (
                datetime.now(tz=timezone.utc).date() - latest_inspection.date
            ).days
            health_score = calculate_hive_health_score(
                brood_frames=latest_inspection.brood_frames,
                honey_frames=latest_inspection.honey_frames,
                varroa_level=0,
                inspection_frequency_days=inspection_gap_days,
            )

        return {
          "hive": {
              "id": hive.id,
              "name": hive.name,
              "type": hive.hive_type,
              "status": hive.status,
              "queen_year": hive.queen_year,
          },
          "apiary": {
              "id": apiary.id if apiary else None,
              "name": apiary.name if apiary else None,
              "latitude": apiary.latitude if apiary else None,
              "longitude": apiary.longitude if apiary else None,
          },
          "latest_inspection": None if latest_inspection is None else {
              "date": latest_inspection.date.isoformat(),
              "queen_seen": latest_inspection.queen_seen,
              "brood_frames": latest_inspection.brood_frames,
              "honey_frames": latest_inspection.honey_frames,
              "pollen_frames": latest_inspection.pollen_frames,
              "temperament": latest_inspection.temperament,
              "notes": latest_inspection.notes,
          },
          "latest_treatment": None if latest_treatment is None else {
              "date": latest_treatment.date.isoformat(),
              "type": latest_treatment.treatment_type,
              "product": latest_treatment.product_name,
              "notes": latest_treatment.notes,
          },
          "recent_alerts": [
              {
                  "title": alert.title,
                  "severity": alert.severity,
                  "type": alert.type,
                  "description": alert.description,
              }
              for alert in alerts
          ],
          "derived": {
              "inspection_gap_days": inspection_gap_days,
              "health_score": health_score,
          },
        }

    def _build_operations_context(
        self,
        *,
        apiaries: list[Apiary],
        hives: list[Hive],
        inspections_by_hive: dict[int, list[Inspection]],
        alerts: list[Alert],
        varroa_reports: list[VarroaReport],
    ) -> dict[str, Any]:
        summaries: list[dict[str, Any]] = []
        alert_counts = {apiary.id: 0 for apiary in apiaries}

        for alert in alerts:
            apiary_id = self._find_closest_apiary_id(
                apiaries=apiaries,
                latitude=alert.latitude,
                longitude=alert.longitude,
            )
            if apiary_id is not None:
                alert_counts[apiary_id] = alert_counts.get(apiary_id, 0) + 1

        for apiary in apiaries:
            apiary_hives = [hive for hive in hives if hive.apiary_id == apiary.id]
            weak_count = 0
            medium_count = 0
            strong_count = 0

            for hive in apiary_hives:
                band = self._classify_hive_strength(
                    hive=hive,
                    inspections=inspections_by_hive.get(hive.id, []),
                )
                if band == "weak":
                    weak_count += 1
                elif band == "medium":
                    medium_count += 1
                else:
                    strong_count += 1

            varroa_values = [
                self._varroa_intensity(report)
                for report in varroa_reports
                if report.apiary_id == apiary.id
            ]
            assessed_count = max(1, weak_count + medium_count + strong_count)
            weak_share = weak_count / assessed_count
            medium_share = medium_count / assessed_count
            varroa_average = (
                sum(varroa_values) / len(varroa_values) if varroa_values else 0.0
            )
            health_score = self._calculate_health_score(
                weak_share=weak_share,
                medium_share=medium_share,
                alert_count=alert_counts.get(apiary.id, 0),
                varroa_average=varroa_average,
            )
            risk_index = (
                weak_count * 3
                + medium_count * 1.5
                + alert_counts.get(apiary.id, 0) * 2
                + varroa_average
            )
            summaries.append(
                {
                    "apiary_id": apiary.id,
                    "apiary_name": apiary.name,
                    "hive_count": len(apiary_hives),
                    "weak_count": weak_count,
                    "medium_count": medium_count,
                    "strong_count": strong_count,
                    "alert_count": alert_counts.get(apiary.id, 0),
                    "varroa_average": round(varroa_average, 1),
                    "health_score": health_score,
                    "risk_index": round(risk_index, 1),
                }
            )

        summaries.sort(key=lambda item: (item["health_score"], -item["risk_index"]))
        return {
            "generated_at": datetime.now(tz=timezone.utc).isoformat(),
            "apiary_count": len(apiaries),
            "alert_count": len(alerts),
            "apiaries": summaries,
        }

    def _heuristic_reply(
        self,
        *,
        hive: Hive,
        inspections: list[Inspection],
        treatments: list[Treatment],
        question: str,
        locale: str,
    ) -> dict[str, str]:
        latest_inspection = inspections[0] if inspections else None
        latest_treatment = treatments[0] if treatments else None
        is_ro = locale.lower().startswith("ro")
        normalized_question = question.strip().lower()

        if latest_inspection is None:
            return self._reply(
                locale=is_ro,
                summary_ro=f"Stupul {hive.name} nu are inca istoric de inspectii, deci nivelul de incredere in evaluare este scazut.",
                summary_en=f"Hive {hive.name} has no inspection history yet, so confidence in the field assessment is low.",
                risk_level="medium",
                next_action_ro="Fa o inspectie completa si inregistreaza puietul, rezervele, prezenta matcii si temperamentul.",
                next_action_en="Perform a full inspection and record brood, stores, queen presence, and temperament.",
                rationale_ro="Fara date de inspectie, BeeACT nu poate confirma daca familia este stabila sau daca intra intr-o zona de risc.",
                rationale_en="Without inspection data, BeeACT cannot confirm whether the colony is stable or drifting into risk.",
            )

        vitality_score = (
            latest_inspection.brood_frames * 2
            + latest_inspection.honey_frames
            + latest_inspection.pollen_frames
            + (2 if latest_inspection.queen_seen else 0)
        )
        risk_level = "low" if vitality_score >= 12 else "medium" if vitality_score >= 7 else "high"
        question_kind = self._classify_question(normalized_question)

        if question_kind == "treatment":
            treatment_hint_ro = (
                "Momentan prioritatea este monitorizarea, nu un tratament nou."
                if risk_level == "low"
                else "Merita sa verifici daca situatia cere tratament sau doar supraveghere stransa."
            )
            treatment_hint_en = (
                "Right now the priority is monitoring rather than a new treatment."
                if risk_level == "low"
                else "It is worth checking whether the situation calls for treatment or only close monitoring."
            )
            recent_treatment_ro = (
                f" Ultimul tratament a fost pe {latest_treatment.date.isoformat()} cu {latest_treatment.product_name}."
                if latest_treatment is not None
                else " Nu exista tratament recent inregistrat."
            )
            recent_treatment_en = (
                f" The latest treatment was on {latest_treatment.date.isoformat()} with {latest_treatment.product_name}."
                if latest_treatment is not None
                else " There is no recent treatment recorded."
            )
            return self._reply(
                locale=is_ro,
                summary_ro=f"Pentru stupul {hive.name}, decizia intre tratament si monitorizare depinde de slabiciunea actuala si de ultimul istoric de interventii.",
                summary_en=f"For hive {hive.name}, the choice between treatment and monitoring depends on current weakness and the latest intervention history.",
                risk_level=risk_level,
                next_action_ro=treatment_hint_ro + recent_treatment_ro,
                next_action_en=treatment_hint_en + recent_treatment_en,
                rationale_ro=(
                    f"Inspectia cea mai noua arata puiet {latest_inspection.brood_frames}, miere {latest_inspection.honey_frames}, polen {latest_inspection.pollen_frames}, "
                    f"iar matca {'a fost vazuta' if latest_inspection.queen_seen else 'nu a fost vazuta'}."
                ),
                rationale_en=(
                    f"The latest inspection shows brood {latest_inspection.brood_frames}, honey {latest_inspection.honey_frames}, pollen {latest_inspection.pollen_frames}, "
                    f"and the queen {'was seen' if latest_inspection.queen_seen else 'was not seen'}."
                ),
            )

        if question_kind == "next_action":
            return self._reply(
                locale=is_ro,
                summary_ro=f"Urmatorul pas pentru {hive.name} trebuie ales in functie de forta curenta a coloniei.",
                summary_en=f"The next step for {hive.name} should be chosen from the colony's current strength profile.",
                risk_level=risk_level,
                next_action_ro=self._next_action_text(
                    locale="ro",
                    hive=hive,
                    inspection=latest_inspection,
                    risk_level=risk_level,
                ),
                next_action_en=self._next_action_text(
                    locale="en",
                    hive=hive,
                    inspection=latest_inspection,
                    risk_level=risk_level,
                ),
                rationale_ro=(
                    f"Inspectia din {latest_inspection.date.isoformat()} arata un scor de vitalitate {vitality_score}, "
                    f"cu temperament {latest_inspection.temperament or 'neprecizat'}."
                ),
                rationale_en=(
                    f"The inspection from {latest_inspection.date.isoformat()} shows a vitality score of {vitality_score}, "
                    f"with temperament {latest_inspection.temperament or 'not specified'}."
                ),
            )

        return self._reply(
            locale=is_ro,
            summary_ro=self._summary_text(locale="ro", hive=hive, risk_level=risk_level),
            summary_en=self._summary_text(locale="en", hive=hive, risk_level=risk_level),
            risk_level=risk_level,
            next_action_ro=self._next_action_text(
                locale="ro",
                hive=hive,
                inspection=latest_inspection,
                risk_level=risk_level,
            ),
            next_action_en=self._next_action_text(
                locale="en",
                hive=hive,
                inspection=latest_inspection,
                risk_level=risk_level,
            ),
            rationale_ro=self._rationale_text(
                locale="ro",
                inspection=latest_inspection,
                treatment=latest_treatment,
                question=question,
            ),
            rationale_en=self._rationale_text(
                locale="en",
                inspection=latest_inspection,
                treatment=latest_treatment,
                question=question,
            ),
        )

    def _heuristic_operations_reply(
        self,
        *,
        context: dict[str, Any],
        locale: str,
    ) -> dict[str, Any]:
        is_ro = locale.lower().startswith("ro")
        apiaries = list(context.get("apiaries", []))
        if not apiaries:
            return {
                "overview": (
                    "Nu exista suficiente date pentru un rezumat operational."
                    if is_ro
                    else "There is not enough data for an operational summary."
                ),
                "focus_area": "Stupine indisponibile" if is_ro else "No apiaries available",
                "priorities": [
                    "Adauga date in teren" if is_ro else "Start collecting field data"
                ],
                "rationale": (
                    "Operational Copilot foloseste inspectii, alerte si varroa."
                    if is_ro
                    else "Operational Copilot uses inspections, alerts, and varroa signals."
                ),
                "source": "heuristic",
            }

        focus = apiaries[0]
        priorities = []

        if focus["weak_count"] > 0:
            priorities.append(
                (
                    f"Programeaza verificarea prioritara pentru {focus['weak_count']} stupi slabi din {focus['apiary_name']}."
                    if is_ro
                    else f"Schedule a priority field check for {focus['weak_count']} weak hives in {focus['apiary_name']}."
                )
            )
        if focus["alert_count"] > 0:
            priorities.append(
                (
                    f"Triaseaza cele {focus['alert_count']} alerte active din {focus['apiary_name']} si confirma interventiile."
                    if is_ro
                    else f"Triage the {focus['alert_count']} active alerts in {focus['apiary_name']} and confirm interventions."
                )
            )
        if focus["varroa_average"] >= 3:
            priorities.append(
                (
                    f"Revizuieste presiunea varroa din {focus['apiary_name']} si pregateste tratamentul daca trendul urca."
                    if is_ro
                    else f"Review varroa pressure in {focus['apiary_name']} and prepare treatment if the signal keeps climbing."
                )
            )
        if not priorities:
            priorities.append(
                (
                    f"Mentine ritmul normal de monitorizare in {focus['apiary_name']} si compara scorul de sanatate cu saptamana trecuta."
                    if is_ro
                    else f"Keep the normal monitoring cadence in {focus['apiary_name']} and compare the health score with last week."
                )
            )

        overview = (
            f"Azi, focusul operational este pe {focus['apiary_name']}, unde scorul de sanatate este {focus['health_score']} si se concentreaza cea mai mare presiune combinata."
            if is_ro
            else f"Today the operational focus is {focus['apiary_name']}, where the health score is {focus['health_score']} and the combined pressure is highest."
        )
        rationale = (
            f"Prioritizarea foloseste stupi slabi ({focus['weak_count']}), alerte ({focus['alert_count']}) si presiunea varroa ({focus['varroa_average']}%)."
            if is_ro
            else f"Prioritization is driven by weak hives ({focus['weak_count']}), alerts ({focus['alert_count']}), and varroa pressure ({focus['varroa_average']}%)."
        )
        return {
            "overview": overview,
            "focus_area": focus["apiary_name"],
            "priorities": priorities[:3],
            "rationale": rationale,
            "source": "heuristic",
        }

    def _heuristic_inspection_draft(
        self,
        *,
        notes: str,
        locale: str,
    ) -> dict[str, Any]:
        is_ro = locale.lower().startswith("ro")
        normalized = notes.lower()
        brood_frames = self._extract_frame_count(
            normalized,
            tokens=("puiet", "brood"),
        )
        honey_frames = self._extract_frame_count(
            normalized,
            tokens=("miere", "honey"),
        )
        pollen_frames = self._extract_frame_count(
            normalized,
            tokens=("polen", "pollen"),
        )
        queen_seen = not any(
            token in normalized
            for token in ("matca nevazuta", "matca nevazut", "queen not seen", "no queen seen")
        )
        if any(token in normalized for token in ("matca vazuta", "queen seen", "matca prezenta")):
            queen_seen = True

        temperament = None
        if any(token in normalized for token in ("agit", "aggressive", "nerv")):
            temperament = "agitated"
        elif any(token in normalized for token in ("calm", "linistit", "bland")):
            temperament = "calm"

        summary = (
            "Am extras automat o schita de inspectie din observatiile introduse."
            if is_ro
            else "I extracted an inspection draft automatically from the provided field notes."
        )
        return {
            "queen_seen": queen_seen,
            "brood_frames": brood_frames,
            "honey_frames": honey_frames,
            "pollen_frames": pollen_frames,
            "temperament": temperament,
            "notes": notes.strip(),
            "summary": summary,
            "source": "heuristic",
        }

    def _classify_question(self, question: str) -> str:
        if any(token in question for token in ("trat", "treat", "monitor")):
            return "treatment"
        if any(token in question for token in ("next", "urmato", "action", "actiune", "azi", "today")):
            return "next_action"
        return "risk"

    def _summary_text(self, *, locale: str, hive: Hive, risk_level: str) -> str:
        is_ro = locale == "ro"
        if risk_level == "low":
            return (
                f"Stupul {hive.name} pare stabil si bine asezat dupa ultima inspectie."
                if is_ro
                else f"Hive {hive.name} looks stable and well settled after the latest inspection."
            )
        if risk_level == "medium":
            return (
                f"Stupul {hive.name} este acceptabil, dar ramane pe watchlist pana confirma ritmul de dezvoltare."
                if is_ro
                else f"Hive {hive.name} is serviceable, but it stays on the watchlist until its build-up confirms."
            )
        return (
            f"Stupul {hive.name} are nevoie de atentie, pentru ca semnele din ultima inspectie indica slabiciune operationala."
            if is_ro
            else f"Hive {hive.name} needs attention because the latest inspection shows operational weakness."
        )

    def _next_action_text(
        self,
        *,
        locale: str,
        hive: Hive,
        inspection: Inspection,
        risk_level: str,
    ) -> str:
        is_ro = locale == "ro"
        if risk_level == "low":
            return (
                "Mentine ritmul normal de inspectie si compara evolutia cu ceilalti stupi puternici din stupina."
                if is_ro
                else "Keep the normal inspection cadence and compare progress with the other strong hives in the apiary."
            )
        if risk_level == "medium":
            return (
                "Reverifica stupul in urmatoarea iesire in teren si confirma prezenta matcii, extinderea puietului si rezervele."
                if is_ro
                else "Re-check the hive in the next field round and confirm queen presence, brood expansion, and stores."
            )
        return (
            "Programeaza o inspectie prioritara, confirma matca si decide daca familia intra pe monitorizare stricta sau pe interventie."
            if is_ro
            else "Schedule a priority inspection, confirm the queen, and decide whether the colony moves to tight monitoring or intervention."
        )

    def _rationale_text(
        self,
        *,
        locale: str,
        inspection: Inspection,
        treatment: Treatment | None,
        question: str,
    ) -> str:
        is_ro = locale == "ro"
        base = (
            f"Ultima inspectie arata puiet {inspection.brood_frames}, miere {inspection.honey_frames}, polen {inspection.pollen_frames}, "
            f"iar matca {'a fost vazuta' if inspection.queen_seen else 'nu a fost vazuta'}."
            if is_ro
            else f"The latest inspection shows brood {inspection.brood_frames}, honey {inspection.honey_frames}, pollen {inspection.pollen_frames}, "
            f"and the queen {'was seen' if inspection.queen_seen else 'was not seen'}."
        )
        if treatment is not None:
            base += (
                f" Ultimul tratament a fost {treatment.product_name} pe {treatment.date.isoformat()}."
                if is_ro
                else f" The latest treatment was {treatment.product_name} on {treatment.date.isoformat()}."
            )
        if question.strip():
            base += (
                f" Raspunsul a fost orientat dupa intrebarea: {question.strip()}"
                if is_ro
                else f" The answer was oriented around the question: {question.strip()}"
            )
        return base

    def _reply(
        self,
        *,
        locale: bool,
        summary_ro: str,
        summary_en: str,
        risk_level: str,
        next_action_ro: str,
        next_action_en: str,
        rationale_ro: str,
        rationale_en: str,
    ) -> dict[str, str]:
        return {
            "summary": summary_ro if locale else summary_en,
            "risk_level": risk_level,
            "next_action": next_action_ro if locale else next_action_en,
            "rationale": rationale_ro if locale else rationale_en,
            "source": "heuristic",
        }

    def _extract_frame_count(self, text: str, *, tokens: tuple[str, ...]) -> int:
        for token in tokens:
            patterns = (
                rf"(\d+)\s*(?:rame|frames?)\s+{token}",
                rf"{token}\s*(\d+)",
                rf"(\d+)\s+{token}",
            )
            for pattern in patterns:
                match = re.search(pattern, text)
                if match:
                    return self._bounded_frames(match.group(1))
        return 0

    def _bounded_frames(self, value: Any) -> int:
        try:
            parsed = int(value)
        except (TypeError, ValueError):
            return 0
        return max(0, min(20, parsed))

    def _classify_hive_strength(
        self,
        *,
        hive: Hive,
        inspections: list[Inspection],
    ) -> str:
        if inspections:
            latest_inspection = inspections[0]
            vitality_score = (
                latest_inspection.brood_frames * 2
                + latest_inspection.honey_frames
                + latest_inspection.pollen_frames
                + (2 if latest_inspection.queen_seen else 0)
            )
            if vitality_score >= 12:
                return "strong"
            if vitality_score >= 7:
                return "medium"
            return "weak"

        normalized_status = hive.status.lower()
        if any(token in normalized_status for token in ("strong", "healthy", "productive")):
            return "strong"
        if any(token in normalized_status for token in ("weak", "critical", "alert")):
            return "weak"
        return "medium"

    def _calculate_health_score(
        self,
        *,
        weak_share: float,
        medium_share: float,
        alert_count: int,
        varroa_average: float,
    ) -> int:
        weak_penalty = weak_share * 45
        medium_penalty = medium_share * 12
        alert_penalty = alert_count * 4.5
        varroa_penalty = varroa_average * 1.8
        raw_score = 100 - weak_penalty - medium_penalty - alert_penalty - varroa_penalty
        return round(max(0, min(100, raw_score)))

    def _varroa_intensity(self, report: VarroaReport) -> float:
        if report.sample_size <= 0:
            return 0.0
        return round((report.mites_count / report.sample_size) * 100, 1)

    def _find_closest_apiary_id(
        self,
        *,
        apiaries: list[Apiary],
        latitude: float | None,
        longitude: float | None,
    ) -> int | None:
        if not apiaries:
            return None
        if latitude is None or longitude is None:
            return apiaries[0].id if len(apiaries) == 1 else None

        nearest_apiary: Apiary | None = None
        nearest_distance: float | None = None
        for apiary in apiaries:
            distance = ((latitude - apiary.latitude) ** 2) + ((longitude - apiary.longitude) ** 2)
            if nearest_distance is None or distance < nearest_distance:
                nearest_distance = distance
                nearest_apiary = apiary
        return nearest_apiary.id if nearest_apiary is not None else None

    def _get_hive_for_user(self, *, hive_id: int, user_id: int) -> Hive:
        stmt = (
            select(Hive)
            .join(Apiary, Hive.apiary_id == Apiary.id)
            .where(Hive.id == hive_id, Apiary.user_id == user_id)
        )
        hive = self.db.scalar(stmt)
        if hive is None:
            raise NotFoundException("Hive not found")
        return hive
