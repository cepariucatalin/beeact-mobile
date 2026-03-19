from __future__ import annotations

"""ORM models for hive inspections."""

from datetime import date
from typing import Optional

from sqlalchemy import Boolean, Date, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Inspection(Base):
    """Inspection entry describing the observed state of a hive on a date."""
    __tablename__ = "inspections"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    hive_id: Mapped[int] = mapped_column(ForeignKey("hives.id", ondelete="CASCADE"))
    date: Mapped[date] = mapped_column(Date, nullable=False, index=True)
    queen_seen: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    brood_frames: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    honey_frames: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    pollen_frames: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    temperament: Mapped[Optional[str]] = mapped_column(String(50))
    notes: Mapped[Optional[str]] = mapped_column(Text)

    hive = relationship("Hive", back_populates="inspections")
