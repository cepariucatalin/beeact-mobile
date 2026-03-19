from app.modules.analytics.health_score import analyze_hive_health, calculate_hive_health_score
from app.modules.analytics.swarm_prediction import predict_swarm_risk


def test_health_score_is_bounded() -> None:
    score = calculate_hive_health_score(10, 10, 0.5, 7)
    assert 0 <= score <= 100


def test_swarm_prediction_returns_valid_level() -> None:
    risk = predict_swarm_risk("spring", 8, 9)
    assert risk in {"LOW", "MEDIUM", "HIGH"}


def test_health_analysis_recommends_treatment_and_queen_check_for_high_risk_hive() -> None:
    analysis = analyze_hive_health(
        brood_frames=2,
        honey_frames=1,
        pollen_frames=0,
        queen_seen=False,
        temperament="agitated",
        varroa_level=8.5,
        inspection_gap_days=16,
        days_since_treatment=50,
    )

    assert analysis.risk_band == "high"
    assert analysis.needs_treatment is True
    assert analysis.needs_feeding is True
    recommendation_keys = {recommendation.action_key for recommendation in analysis.recommendations}
    assert "treat_now" in recommendation_keys
    assert "feed_now" in recommendation_keys
    assert "queen_check" in recommendation_keys


def test_health_analysis_recommends_monitoring_for_stable_hive() -> None:
    analysis = analyze_hive_health(
        brood_frames=4,
        honey_frames=5,
        pollen_frames=3,
        queen_seen=True,
        temperament="calm",
        varroa_level=1.2,
        inspection_gap_days=4,
        days_since_treatment=10,
    )

    assert analysis.risk_band in {"low", "medium"}
    assert analysis.needs_treatment is False
    assert analysis.needs_feeding is False
    assert analysis.recommendations[0].action_key == "monitor"
