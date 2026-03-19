"""Swarm-risk prediction helpers."""

def predict_swarm_risk(season: str, brood_size: int, population: int) -> str:
    """Estimate swarming risk from seasonality, brood size, and population."""
    risk_score = 0

    if season.lower() in {"spring", "early_summer"}:
        risk_score += 2
    if brood_size >= 7:
        risk_score += 1
    if population >= 8:
        risk_score += 1

    if risk_score <= 1:
        return "LOW"
    if risk_score == 2:
        return "MEDIUM"
    return "HIGH"
