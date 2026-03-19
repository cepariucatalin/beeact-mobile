from __future__ import annotations

"""Pydantic schemas for hive API operations."""

from datetime import datetime

from pydantic import BaseModel, Field


class HiveCreate(BaseModel):
    """Payload used to create a hive inside an apiary."""
    apiary_id: int
    name: str = Field(min_length=1, max_length=255)
    hive_type: str = Field(min_length=1, max_length=100)
    queen_year: int | None = Field(default=None, ge=2000, le=2100)
    status: str = Field(default="active", min_length=1, max_length=50)


class HiveRead(HiveCreate):
    """API representation of a hive stored in the database."""
    id: int
    created_at: datetime

    model_config = {"from_attributes": True}
