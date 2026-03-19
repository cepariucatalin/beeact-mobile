from __future__ import annotations

"""Pydantic schemas for alert responses."""

from datetime import datetime

from pydantic import BaseModel


class AlertRead(BaseModel):
    """API representation of an alert entry."""
    id: int
    type: str
    title: str
    description: str
    latitude: float | None
    longitude: float | None
    severity: str
    created_at: datetime

    model_config = {"from_attributes": True}
