from app.core.auth import create_access_token, create_refresh_token


def test_create_access_token_returns_string() -> None:
    token = create_access_token("1")
    assert isinstance(token, str)
    assert token


def test_create_refresh_token_returns_string() -> None:
    token = create_refresh_token("1")
    assert isinstance(token, str)
    assert token
