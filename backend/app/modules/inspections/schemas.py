from __future__ import annotations

"""Pydantic schemas for inspection API operations."""

from datetime import date

from pydantic import BaseModel, Field


class InspectionCreate(BaseModel):
    """Payload used to create a hive inspection."""
    hive_id: int
    date: date
    queen_seen: bool = False
    brood_frames: int = Field(default=0, ge=0, le=20)
    honey_frames: int = Field(default=0, ge=0, le=20)
    pollen_frames: int = Field(default=0, ge=0, le=20)
    temperament: str | None = Field(default=None, max_length=50)
    notes: str | None = None


class InspectionRead(InspectionCreate):
    """API representation of an inspection entry."""
    id: int

    model_config = {"from_attributes": True}
