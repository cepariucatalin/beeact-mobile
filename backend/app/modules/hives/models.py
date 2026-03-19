from __future__ import annotations

"""ORM models for hive management."""

from datetime import datetime
from typing import Optional

from sqlalchemy import DateTime, ForeignKey, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Hive(Base):
    """Hive entity belonging to an apiary."""
    __tablename__ = "hives"

    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    apiary_id: Mapped[int] = mapped_column(ForeignKey("apiaries.id", ondelete="CASCADE"))
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    hive_type: Mapped[str] = mapped_column(String(100), nullable=False)
    queen_year: Mapped[Optional[int]] = mapped_column(Integer)
    status: Mapped[str] = mapped_column(String(50), nullable=False, default="active")
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False,
    )

    apiary = relationship("Apiary", back_populates="hives")
    inspections = relationship(
        "Inspection",
        back_populates="hive",
        cascade="all, delete-orphan",
    )
    treatments = relationship(
        "Treatment",
        back_populates="hive",
        cascade="all, delete-orphan",
    )
