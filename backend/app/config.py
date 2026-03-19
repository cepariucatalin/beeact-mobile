from __future__ import annotations

"""Central application settings loaded from environment variables."""

from functools import lru_cache
from typing import Optional

from pydantic import Field
from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Typed runtime configuration for the entire backend."""
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )

    app_name: str = "Beekeeping Intelligence API"
    environment: str = Field(default="development")
    debug: bool = Field(default=True)

    postgres_user: str = Field(default="beeact")
    postgres_password: str = Field(default="beeact")
    postgres_host: str = Field(default="localhost")
    postgres_port: int = Field(default=5432)
    postgres_db: str = Field(default="beeact")
    database_url_override: Optional[str] = Field(default=None, validation_alias="DATABASE_URL")

    redis_url: str = Field(default="redis://localhost:6379/0")

    jwt_secret_key: str = Field(default="change-me")
    jwt_refresh_secret_key: str = Field(default="change-me-refresh")
    jwt_algorithm: str = Field(default="HS256")
    jwt_access_token_expire_minutes: int = Field(default=30)
    jwt_refresh_token_expire_days: int = Field(default=7)

    cors_origins: list[str] = Field(default_factory=lambda: ["*"])
    rate_limit_enabled: bool = Field(default=True)
    rate_limit_requests: int = Field(default=100)
    rate_limit_window_seconds: int = Field(default=60)
    weather_api_key: str | None = Field(default=None)
    mapbox_api_key: str | None = Field(default=None)
    firebase_credentials_path: str | None = Field(default=None)
    openai_api_key: str | None = Field(default=None)
    openai_model: str = Field(default="gpt-5-mini")

    @field_validator("debug", mode="before")
    @classmethod
    def normalize_debug(cls, value: object) -> object:
        """Accept common non-boolean env values used in local shells and CI."""
        if isinstance(value, str):
            lowered = value.strip().lower()
            if lowered in {"release", "prod", "production", "off", "no", "0", "false"}:
                return False
            if lowered in {"dev", "development", "on", "yes", "1", "true"}:
                return True
        return value

    @property
    def database_url(self) -> str:
        if self.database_url_override:
            return self.database_url_override
        return (
            f"postgresql+psycopg://{self.postgres_user}:{self.postgres_password}"
            f"@{self.postgres_host}:{self.postgres_port}/{self.postgres_db}"
        )


@lru_cache
def get_settings() -> Settings:
    """Return a cached settings instance to avoid reloading `.env` repeatedly."""
    return Settings()
