"""Pydantic schemas for varroa reporting and heatmap responses."""

from datetime import date

from pydantic import BaseModel, Field


class VarroaReportCreate(BaseModel):
    """Payload used to submit a varroa report."""
    apiary_id: int
    method: str = Field(min_length=1, max_length=100)
    mites_count: int = Field(ge=0)
    sample_size: int = Field(gt=0)
    date: date
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)


class VarroaReportRead(VarroaReportCreate):
    """API representation of a persisted varroa report."""
    id: int
    user_id: int

    model_config = {"from_attributes": True}


class VarroaMapPoint(BaseModel):
    """Heatmap-ready point containing position and varroa intensity."""
    latitude: float
    longitude: float
    varroa_intensity: float
