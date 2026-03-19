from __future__ import annotations

"""Hive health analysis helpers."""

from dataclasses import dataclass


@dataclass(frozen=True)
class HiveRecommendation:
    """Actionable recommendation derived from hive health analysis."""

    action_key: str
    title: str
    description: str
    severity: str


@dataclass(frozen=True)
class HiveHealthAnalysis:
    """Composite hive health assessment used by alerts and assistants."""

    health_score: int
    colony_strength_score: int
    resource_score: int
    varroa_risk_score: int
    swarm_risk_score: int
    needs_feeding: bool
    needs_treatment: bool
    swarm_risk: bool
    risk_band: str
    recommendations: tuple[HiveRecommendation, ...]


def calculate_hive_health_score(
    brood_frames: int,
    honey_frames: int,
    varroa_level: float,
    inspection_frequency_days: int,
) -> int:
    """Backwards-compatible bounded hive health score helper."""
    analysis = analyze_hive_health(
        brood_frames=brood_frames,
        honey_frames=honey_frames,
        pollen_frames=0,
        queen_seen=True,
        temperament=None,
        varroa_level=varroa_level,
        inspection_gap_days=inspection_frequency_days,
        days_since_treatment=None,
    )
    return analysis.health_score


def analyze_hive_health(
    *,
    brood_frames: int,
    honey_frames: int,
    pollen_frames: int,
    queen_seen: bool,
    temperament: str | None,
    varroa_level: float,
    inspection_gap_days: int,
    days_since_treatment: int | None,
) -> HiveHealthAnalysis:
    """Create a richer health assessment from operational hive indicators."""
    normalized_temperament = (temperament or "").strip().lower()
    agitation_penalty = 10 if any(token in normalized_temperament for token in ("agit", "aggress", "nerv")) else 0

    colony_strength_score = (
        min(brood_frames * 8, 48)
        + min(honey_frames * 3, 18)
        + min(pollen_frames * 4, 20)
        + (10 if queen_seen else -12)
        - agitation_penalty
    )
    colony_strength_score = _clamp(colony_strength_score, 0, 100)

    resource_score = (
        35
        + min(honey_frames * 9, 36)
        + min(pollen_frames * 10, 30)
        - (10 if brood_frames >= 7 and honey_frames <= 2 else 0)
    )
    resource_score = _clamp(resource_score, 0, 100)

    treatment_gap_penalty = 0
    if days_since_treatment is None:
        treatment_gap_penalty = 8 if varroa_level >= 3 else 0
    elif days_since_treatment > 45:
        treatment_gap_penalty = 12
    elif days_since_treatment > 30:
        treatment_gap_penalty = 6

    varroa_risk_score = _clamp(
        round((varroa_level * 10) + treatment_gap_penalty),
        0,
        100,
    )

    swarm_risk_score = (
        8
        + (16 if queen_seen else 0)
        + min(brood_frames * 7, 42)
        + min(honey_frames * 4, 20)
        + (10 if resource_score >= 70 else 0)
        - (10 if agitation_penalty > 0 else 0)
    )
    if brood_frames <= 4:
        swarm_risk_score -= 16
    swarm_risk_score = _clamp(swarm_risk_score, 0, 100)

    inspection_penalty = min(max(inspection_gap_days - 7, 0) * 2, 20)
    health_score = round(
        (colony_strength_score * 0.42)
        + (resource_score * 0.23)
        + ((100 - varroa_risk_score) * 0.23)
        + ((100 - swarm_risk_score) * 0.12)
        - inspection_penalty
    )
    health_score = _clamp(health_score, 0, 100)

    needs_feeding = resource_score < 42 or honey_frames <= 1 or pollen_frames <= 1
    needs_treatment = varroa_level >= 6 or (varroa_level >= 4 and (days_since_treatment or 999) > 30)
    swarm_risk = swarm_risk_score >= 68 and brood_frames >= 6 and queen_seen

    recommendations = []
    if needs_treatment:
        recommendations.append(
            HiveRecommendation(
                action_key="treat_now",
                title="Treat now",
                description="Varroa pressure is elevated and the colony needs a treatment decision now.",
                severity="high",
            )
        )
    if needs_feeding:
        recommendations.append(
            HiveRecommendation(
                action_key="feed_now",
                title="Feed colony",
                description="Stores are trending low, so feeding support should be prepared before the next gap widens.",
                severity="medium",
            )
        )
    if swarm_risk:
        recommendations.append(
            HiveRecommendation(
                action_key="swarm_risk",
                title="Swarm risk",
                description="Brood and colony momentum indicate an elevated swarming risk that should be checked in the field.",
                severity="medium",
            )
        )
    if not queen_seen:
        recommendations.append(
            HiveRecommendation(
                action_key="queen_check",
                title="Confirm queen",
                description="The queen was not seen, so the hive should be rechecked before making major treatment decisions.",
                severity="high",
            )
        )
    if not recommendations and health_score >= 70:
        recommendations.append(
            HiveRecommendation(
                action_key="monitor",
                title="Monitor normally",
                description="The colony looks stable enough for the normal field cadence.",
                severity="low",
            )
        )

    if health_score >= 78:
        risk_band = "low"
    elif health_score >= 52:
        risk_band = "medium"
    else:
        risk_band = "high"

    return HiveHealthAnalysis(
        health_score=health_score,
        colony_strength_score=colony_strength_score,
        resource_score=resource_score,
        varroa_risk_score=varroa_risk_score,
        swarm_risk_score=swarm_risk_score,
        needs_feeding=needs_feeding,
        needs_treatment=needs_treatment,
        swarm_risk=swarm_risk,
        risk_band=risk_band,
        recommendations=tuple(recommendations),
    )


def _clamp(value: int, lower: int, upper: int) -> int:
    return max(lower, min(upper, value))
