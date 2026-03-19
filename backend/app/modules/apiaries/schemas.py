from __future__ import annotations

"""Pydantic schemas for apiary API operations."""

from datetime import datetime

from pydantic import BaseModel, Field


class ApiaryCreate(BaseModel):
    """Payload used to create a new apiary."""
    name: str = Field(min_length=1, max_length=255)
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    notes: str | None = None


class ApiaryRead(ApiaryCreate):
    """API representation of an apiary persisted in the database."""
    id: int
    user_id: int
    created_at: datetime

    model_config = {"from_attributes": True}
