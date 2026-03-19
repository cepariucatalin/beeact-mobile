from __future__ import annotations

"""ORM models for hive treatments."""

from datetime import date
from typing import Optional

from sqlalchemy import Date, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Treatment(Base):
    """Treatment record applied to a hive."""
    __tablename__ = "treatments"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    hive_id: Mapped[int] = mapped_column(ForeignKey("hives.id", ondelete="CASCADE"))
    treatment_type: Mapped[str] = mapped_column(String(100), nullable=False)
    product_name: Mapped[str] = mapped_column(String(255), nullable=False)
    date: Mapped[date] = mapped_column(Date, nullable=False, index=True)
    notes: Mapped[Optional[str]] = mapped_column(Text)

    hive = relationship("Hive", back_populates="treatments")
