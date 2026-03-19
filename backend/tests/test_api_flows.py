from __future__ import annotations


def register_user(client, email: str, name: str, country: str = "RO") -> dict:
    response = client.post(
        "/api/v1/auth/register",
        json={
            "email": email,
            "password": "StrongPass123",
            "name": name,
            "country": country,
        },
    )
    assert response.status_code == 201
    return response.json()


def auth_headers(access_token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {access_token}"}


def test_auth_register_login_and_me_flow(client) -> None:
    register_payload = register_user(client, "ana@example.com", "Ana")
    access_token = register_payload["tokens"]["access_token"]

    me_response = client.get("/api/v1/auth/me", headers=auth_headers(access_token))
    assert me_response.status_code == 200
    assert me_response.json()["email"] == "ana@example.com"

    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "ana@example.com", "password": "StrongPass123"},
    )
    assert login_response.status_code == 200
    assert login_response.json()["user"]["name"] == "Ana"
    assert login_response.json()["tokens"]["access_token"]


def test_protected_endpoint_requires_bearer_token(client) -> None:
    response = client.get("/api/v1/apiaries")
    assert response.status_code == 403


def test_apiary_and_hive_crud_flow(client) -> None:
    register_payload = register_user(client, "maria@example.com", "Maria")
    headers = auth_headers(register_payload["tokens"]["access_token"])

    create_apiary_response = client.post(
        "/api/v1/apiaries",
        headers=headers,
        json={
            "name": "Apiary Alpha",
            "latitude": 45.76,
            "longitude": 21.23,
            "notes": "Primary apiary",
        },
    )
    assert create_apiary_response.status_code == 201
    apiary = create_apiary_response.json()

    list_apiaries_response = client.get("/api/v1/apiaries", headers=headers)
    assert list_apiaries_response.status_code == 200
    assert len(list_apiaries_response.json()) == 1

    create_hive_response = client.post(
        "/api/v1/hives",
        headers=headers,
        json={
            "apiary_id": apiary["id"],
            "name": "Hive A1",
            "hive_type": "Langstroth",
            "queen_year": 2025,
            "status": "active",
        },
    )
    assert create_hive_response.status_code == 201
    hive = create_hive_response.json()

    get_hive_response = client.get(f"/api/v1/hives/{hive['id']}", headers=headers)
    assert get_hive_response.status_code == 200
    assert get_hive_response.json()["name"] == "Hive A1"

    delete_hive_response = client.delete(f"/api/v1/hives/{hive['id']}", headers=headers)
    assert delete_hive_response.status_code == 204

    delete_apiary_response = client.delete(f"/api/v1/apiaries/{apiary['id']}", headers=headers)
    assert delete_apiary_response.status_code == 204


def test_resource_ownership_is_enforced_between_users(client) -> None:
    owner_payload = register_user(client, "owner@example.com", "Owner")
    other_payload = register_user(client, "other@example.com", "Other")

    owner_headers = auth_headers(owner_payload["tokens"]["access_token"])
    other_headers = auth_headers(other_payload["tokens"]["access_token"])

    create_apiary_response = client.post(
        "/api/v1/apiaries",
        headers=owner_headers,
        json={
            "name": "Private Apiary",
            "latitude": 46.77,
            "longitude": 23.59,
            "notes": "Owner only",
        },
    )
    apiary_id = create_apiary_response.json()["id"]

    forbidden_get = client.get(f"/api/v1/apiaries/{apiary_id}", headers=other_headers)
    assert forbidden_get.status_code == 403

    forbidden_delete = client.delete(f"/api/v1/apiaries/{apiary_id}", headers=other_headers)
    assert forbidden_delete.status_code == 403

    create_hive_response = client.post(
        "/api/v1/hives",
        headers=owner_headers,
        json={
            "apiary_id": apiary_id,
            "name": "Owner Hive",
            "hive_type": "Dadant",
            "queen_year": 2024,
            "status": "active",
        },
    )
    hive_id = create_hive_response.json()["id"]

    missing_hive_for_other = client.get(f"/api/v1/hives/{hive_id}", headers=other_headers)
    assert missing_hive_for_other.status_code == 404


def test_inspections_treatments_varroa_alerts_and_maps_flow(client) -> None:
    register_payload = register_user(client, "geo@example.com", "Geo")
    headers = auth_headers(register_payload["tokens"]["access_token"])

    create_apiary_response = client.post(
        "/api/v1/apiaries",
        headers=headers,
        json={
            "name": "Geo Apiary",
            "latitude": 44.43,
            "longitude": 26.10,
            "notes": "Bucharest zone",
        },
    )
    assert create_apiary_response.status_code == 201
    apiary = create_apiary_response.json()

    create_hive_response = client.post(
        "/api/v1/hives",
        headers=headers,
        json={
            "apiary_id": apiary["id"],
            "name": "Geo Hive",
            "hive_type": "Langstroth",
            "queen_year": 2025,
            "status": "active",
        },
    )
    assert create_hive_response.status_code == 201
    hive = create_hive_response.json()

    inspection_response = client.post(
        "/api/v1/inspections",
        headers=headers,
        json={
            "hive_id": hive["id"],
            "date": "2026-03-15",
            "queen_seen": True,
            "brood_frames": 1,
            "honey_frames": 4,
            "pollen_frames": 2,
            "temperament": "calm",
            "notes": "Low brood check",
        },
    )
    assert inspection_response.status_code == 201

    inspections_response = client.get(f"/api/v1/inspections/{hive['id']}", headers=headers)
    assert inspections_response.status_code == 200
    assert len(inspections_response.json()) == 1

    treatment_response = client.post(
        "/api/v1/treatments",
        headers=headers,
        json={
            "hive_id": hive["id"],
            "treatment_type": "varroa",
            "product_name": "Oxalic Acid",
            "date": "2026-03-15",
            "notes": "Spring treatment",
        },
    )
    assert treatment_response.status_code == 201

    treatments_response = client.get(f"/api/v1/treatments/{hive['id']}", headers=headers)
    assert treatments_response.status_code == 200
    assert len(treatments_response.json()) == 1

    varroa_report_response = client.post(
        "/api/v1/varroa/report",
        headers=headers,
        json={
            "apiary_id": apiary["id"],
            "method": "sugar_roll",
            "mites_count": 12,
            "sample_size": 100,
            "date": "2026-03-15",
            "latitude": apiary["latitude"],
            "longitude": apiary["longitude"],
        },
    )
    assert varroa_report_response.status_code == 201
    assert varroa_report_response.json()["user_id"] == register_payload["user"]["id"]

    varroa_map_response = client.get("/api/v1/varroa/map", headers=headers)
    assert varroa_map_response.status_code == 200
    assert len(varroa_map_response.json()) == 1
    assert varroa_map_response.json()[0]["varroa_intensity"] == 12.0

    alerts_response = client.get("/api/v1/alerts", headers=headers)
    assert alerts_response.status_code == 200
    alerts = alerts_response.json()
    alert_titles = {alert["title"] for alert in alerts}
    assert "Treat now" in alert_titles
    assert any(alert["type"] == "treat_now" and alert["severity"] == "high" for alert in alerts)

    apiary_map_response = client.get("/api/v1/map/apiaries", headers=headers)
    assert apiary_map_response.status_code == 200
    assert len(apiary_map_response.json()) == 1
    assert apiary_map_response.json()[0]["name"] == "Geo Apiary"

    aggregated_varroa_map_response = client.get("/api/v1/map/varroa", headers=headers)
    assert aggregated_varroa_map_response.status_code == 200
    assert len(aggregated_varroa_map_response.json()) == 1
    assert aggregated_varroa_map_response.json()[0]["varroa_intensity"] == 12.0


def test_assistant_and_natural_logging_endpoints_return_structured_replies(client) -> None:
    register_payload = register_user(client, "assistant@example.com", "Assistant")
    headers = auth_headers(register_payload["tokens"]["access_token"])

    create_apiary_response = client.post(
        "/api/v1/apiaries",
        headers=headers,
        json={
            "name": "Assistant Apiary",
            "latitude": 45.76,
            "longitude": 24.15,
            "notes": "Assistant testing zone",
        },
    )
    assert create_apiary_response.status_code == 201
    apiary = create_apiary_response.json()

    create_hive_response = client.post(
        "/api/v1/hives",
        headers=headers,
        json={
            "apiary_id": apiary["id"],
            "name": "Assistant Hive",
            "hive_type": "Langstroth",
            "queen_year": 2025,
            "status": "active",
        },
    )
    assert create_hive_response.status_code == 201
    hive = create_hive_response.json()

    inspection_response = client.post(
        "/api/v1/inspections",
        headers=headers,
        json={
            "hive_id": hive["id"],
            "date": "2026-03-15",
            "queen_seen": False,
            "brood_frames": 2,
            "honey_frames": 1,
            "pollen_frames": 1,
            "temperament": "agitated",
            "notes": "Weak pattern, low stores",
        },
    )
    assert inspection_response.status_code == 201

    assistant_response = client.post(
        f"/api/v1/assistant/hive/{hive['id']}",
        headers=headers,
        json={
            "question": "What should I do next with this hive?",
            "locale": "en",
        },
    )
    assert assistant_response.status_code == 200
    assistant_payload = assistant_response.json()
    assert assistant_payload["summary"]
    assert assistant_payload["next_action"]
    assert assistant_payload["risk_level"] in {"low", "medium", "high"}
    assert assistant_payload["source"] in {"heuristic", "openai"}

    operations_response = client.post(
        "/api/v1/assistant/operations",
        headers=headers,
        json={"locale": "en"},
    )
    assert operations_response.status_code == 200
    operations_payload = operations_response.json()
    assert operations_payload["overview"]
    assert operations_payload["focus_area"]
    assert 1 <= len(operations_payload["priorities"]) <= 3
    assert operations_payload["source"] in {"heuristic", "openai"}

    draft_response = client.post(
        f"/api/v1/assistant/inspection-draft/hive/{hive['id']}",
        headers=headers,
        json={
            "notes": "queen not seen, 2 brood frames, 1 honey frame, colony agitated",
            "locale": "en",
        },
    )
    assert draft_response.status_code == 200
    draft_payload = draft_response.json()
    assert draft_payload["brood_frames"] >= 0
    assert draft_payload["honey_frames"] >= 0
    assert draft_payload["summary"]
    assert draft_payload["source"] in {"heuristic", "openai"}


def test_secondary_user_cannot_access_other_users_inspections_treatments_or_varroa(client) -> None:
    owner_payload = register_user(client, "secure-owner@example.com", "SecureOwner")
    viewer_payload = register_user(client, "secure-viewer@example.com", "SecureViewer")

    owner_headers = auth_headers(owner_payload["tokens"]["access_token"])
    viewer_headers = auth_headers(viewer_payload["tokens"]["access_token"])

    apiary_response = client.post(
        "/api/v1/apiaries",
        headers=owner_headers,
        json={
            "name": "Owner Secure Apiary",
            "latitude": 47.15,
            "longitude": 27.58,
            "notes": "Owner space",
        },
    )
    apiary_id = apiary_response.json()["id"]

    hive_response = client.post(
        "/api/v1/hives",
        headers=owner_headers,
        json={
            "apiary_id": apiary_id,
            "name": "Secure Hive",
            "hive_type": "Dadant",
            "queen_year": 2025,
            "status": "active",
        },
    )
    hive_id = hive_response.json()["id"]

    owner_inspection = client.post(
        "/api/v1/inspections",
        headers=owner_headers,
        json={
            "hive_id": hive_id,
            "date": "2026-03-15",
            "queen_seen": True,
            "brood_frames": 5,
            "honey_frames": 4,
            "pollen_frames": 3,
            "temperament": "calm",
            "notes": "Owner inspection",
        },
    )
    assert owner_inspection.status_code == 201

    owner_treatment = client.post(
        "/api/v1/treatments",
        headers=owner_headers,
        json={
            "hive_id": hive_id,
            "treatment_type": "feeding",
            "product_name": "Syrup",
            "date": "2026-03-15",
            "notes": "Owner feeding",
        },
    )
    assert owner_treatment.status_code == 201

    owner_varroa = client.post(
        "/api/v1/varroa/report",
        headers=owner_headers,
        json={
            "apiary_id": apiary_id,
            "method": "alcohol_wash",
            "mites_count": 4,
            "sample_size": 100,
            "date": "2026-03-15",
            "latitude": 47.15,
            "longitude": 27.58,
        },
    )
    assert owner_varroa.status_code == 201

    hidden_inspections = client.get(f"/api/v1/inspections/{hive_id}", headers=viewer_headers)
    assert hidden_inspections.status_code == 404

    hidden_treatments = client.get(f"/api/v1/treatments/{hive_id}", headers=viewer_headers)
    assert hidden_treatments.status_code == 404

    forbidden_varroa_report = client.post(
        "/api/v1/varroa/report",
        headers=viewer_headers,
        json={
            "apiary_id": apiary_id,
            "method": "sugar_roll",
            "mites_count": 8,
            "sample_size": 100,
            "date": "2026-03-15",
            "latitude": 47.15,
            "longitude": 27.58,
        },
    )
    assert forbidden_varroa_report.status_code == 403

    viewer_varroa_map = client.get("/api/v1/varroa/map", headers=viewer_headers)
    assert viewer_varroa_map.status_code == 200
    assert viewer_varroa_map.json() == []

    viewer_apiary_map = client.get("/api/v1/map/apiaries", headers=viewer_headers)
    assert viewer_apiary_map.status_code == 200
    assert viewer_apiary_map.json() == []
