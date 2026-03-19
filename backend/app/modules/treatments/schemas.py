from __future__ import annotations

"""Pydantic schemas for treatment API operations."""

from datetime import date

from pydantic import BaseModel, Field


class TreatmentCreate(BaseModel):
    """Payload used to record a treatment on a hive."""
    hive_id: int
    treatment_type: str = Field(min_length=1, max_length=100)
    product_name: str = Field(min_length=1, max_length=255)
    date: date
    notes: str | None = None


class TreatmentRead(TreatmentCreate):
    """API representation of a treatment record."""
    id: int

    model_config = {"from_attributes": True}
