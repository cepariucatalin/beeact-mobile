from __future__ import annotations

"""SQLAlchemy database configuration and session management."""

from collections.abc import Generator

from sqlalchemy import MetaData, create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.config import get_settings


NAMING_CONVENTION = {
    "ix": "ix_%(column_0_label)s",
    "uq": "uq_%(table_name)s_%(column_0_name)s",
    "ck": "ck_%(table_name)s_%(constraint_name)s",
    "fk": "fk_%(table_name)s_%(column_0_name)s_%(referred_table_name)s",
    "pk": "pk_%(table_name)s",
}


class Base(DeclarativeBase):
    """Shared SQLAlchemy declarative base for all ORM models."""
    metadata = MetaData(naming_convention=NAMING_CONVENTION)


settings = get_settings()


def create_db_engine(database_url: str | None = None):
    """Create a SQLAlchemy engine using runtime settings or an explicit URL."""
    resolved_database_url = database_url or settings.database_url
    engine_kwargs = {"future": True, "pool_pre_ping": True}
    if resolved_database_url.startswith("sqlite"):
        engine_kwargs["connect_args"] = {"check_same_thread": False}
    return create_engine(resolved_database_url, **engine_kwargs)


engine = create_db_engine()
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False, class_=Session)


def get_db_session() -> Generator[Session, None, None]:
    """Yield a database session per request and close it safely afterwards."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
