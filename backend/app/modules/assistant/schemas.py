from __future__ import annotations

"""Schemas for AI assistant requests and responses."""

from pydantic import BaseModel, Field


class AssistantQuestionCreate(BaseModel):
    """User question sent to the field assistant."""

    question: str = Field(min_length=1, max_length=500)
    locale: str = Field(default="en", min_length=2, max_length=10)


class OperationsCopilotRequest(BaseModel):
    """Locale preference for operational copilot summaries."""

    locale: str = Field(default="en", min_length=2, max_length=10)


class InspectionDraftRequest(BaseModel):
    """Free-text field notes that should be turned into an inspection draft."""

    notes: str = Field(min_length=3, max_length=1500)
    locale: str = Field(default="en", min_length=2, max_length=10)


class AssistantReplyRead(BaseModel):
    """Structured reply returned by the field assistant."""

    summary: str
    risk_level: str
    next_action: str
    rationale: str
    source: str


class OperationsCopilotReplyRead(BaseModel):
    """Structured reply returned by the operational copilot."""

    overview: str
    focus_area: str
    priorities: list[str]
    rationale: str
    source: str


class InspectionDraftRead(BaseModel):
    """Structured inspection draft extracted from free-text notes."""

    queen_seen: bool
    brood_frames: int
    honey_frames: int
    pollen_frames: int
    temperament: str | None = None
    notes: str | None = None
    summary: str
    source: str
