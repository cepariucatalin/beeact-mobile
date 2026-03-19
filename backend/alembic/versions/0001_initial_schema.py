"""initial schema

Revision ID: 0001_initial_schema
Revises:
Create Date: 2026-03-15 00:00:00
"""

from alembic import op
import sqlalchemy as sa


revision = "0001_initial_schema"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "alerts",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("type", sa.String(length=100), nullable=False),
        sa.Column("title", sa.String(length=255), nullable=False),
        sa.Column("description", sa.Text(), nullable=False),
        sa.Column("latitude", sa.Float(), nullable=True),
        sa.Column("longitude", sa.Float(), nullable=True),
        sa.Column("severity", sa.String(length=50), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_alerts_id", "alerts", ["id"], unique=False)
    op.create_index("ix_alerts_severity", "alerts", ["severity"], unique=False)
    op.create_index("ix_alerts_type", "alerts", ["type"], unique=False)

    op.create_table(
        "users",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("email", sa.String(length=255), nullable=False),
        sa.Column("password_hash", sa.String(length=255), nullable=False),
        sa.Column("name", sa.String(length=255), nullable=False),
        sa.Column("country", sa.String(length=100), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_users_email", "users", ["email"], unique=True)
    op.create_index("ix_users_id", "users", ["id"], unique=False)

    op.create_table(
        "weather_cache",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("latitude", sa.Float(), nullable=False),
        sa.Column("longitude", sa.Float(), nullable=False),
        sa.Column("temperature", sa.Float(), nullable=False),
        sa.Column("humidity", sa.Float(), nullable=False),
        sa.Column("wind_speed", sa.Float(), nullable=False),
        sa.Column("timestamp", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_weather_cache_id", "weather_cache", ["id"], unique=False)
    op.create_index("ix_weather_cache_latitude", "weather_cache", ["latitude"], unique=False)
    op.create_index("ix_weather_cache_longitude", "weather_cache", ["longitude"], unique=False)
    op.create_index("ix_weather_cache_timestamp", "weather_cache", ["timestamp"], unique=False)

    op.create_table(
        "apiaries",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("name", sa.String(length=255), nullable=False),
        sa.Column("latitude", sa.Float(), nullable=False),
        sa.Column("longitude", sa.Float(), nullable=False),
        sa.Column("notes", sa.Text(), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
    )
    op.create_index("ix_apiaries_id", "apiaries", ["id"], unique=False)
    op.create_index("ix_apiaries_latitude", "apiaries", ["latitude"], unique=False)
    op.create_index("ix_apiaries_longitude", "apiaries", ["longitude"], unique=False)

    op.create_table(
        "hives",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("apiary_id", sa.Integer(), nullable=False),
        sa.Column("name", sa.String(length=255), nullable=False),
        sa.Column("hive_type", sa.String(length=100), nullable=False),
        sa.Column("queen_year", sa.Integer(), nullable=True),
        sa.Column("status", sa.String(length=50), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.ForeignKeyConstraint(["apiary_id"], ["apiaries.id"], ondelete="CASCADE"),
    )
    op.create_index("ix_hives_id", "hives", ["id"], unique=False)

    op.create_table(
        "inspections",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("hive_id", sa.Integer(), nullable=False),
        sa.Column("date", sa.Date(), nullable=False),
        sa.Column("queen_seen", sa.Boolean(), nullable=False, server_default=sa.text("false")),
        sa.Column("brood_frames", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("honey_frames", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("pollen_frames", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("temperament", sa.String(length=50), nullable=True),
        sa.Column("notes", sa.Text(), nullable=True),
        sa.ForeignKeyConstraint(["hive_id"], ["hives.id"], ondelete="CASCADE"),
    )
    op.create_index("ix_inspections_date", "inspections", ["date"], unique=False)
    op.create_index("ix_inspections_id", "inspections", ["id"], unique=False)

    op.create_table(
        "treatments",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("hive_id", sa.Integer(), nullable=False),
        sa.Column("treatment_type", sa.String(length=100), nullable=False),
        sa.Column("product_name", sa.String(length=255), nullable=False),
        sa.Column("date", sa.Date(), nullable=False),
        sa.Column("notes", sa.Text(), nullable=True),
        sa.ForeignKeyConstraint(["hive_id"], ["hives.id"], ondelete="CASCADE"),
    )
    op.create_index("ix_treatments_date", "treatments", ["date"], unique=False)
    op.create_index("ix_treatments_id", "treatments", ["id"], unique=False)

    op.create_table(
        "varroa_reports",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column("apiary_id", sa.Integer(), nullable=False),
        sa.Column("method", sa.String(length=100), nullable=False),
        sa.Column("mites_count", sa.Integer(), nullable=False),
        sa.Column("sample_size", sa.Integer(), nullable=False),
        sa.Column("date", sa.Date(), nullable=False),
        sa.Column("latitude", sa.Float(), nullable=False),
        sa.Column("longitude", sa.Float(), nullable=False),
        sa.ForeignKeyConstraint(["apiary_id"], ["apiaries.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
    )
    op.create_index("ix_varroa_reports_date", "varroa_reports", ["date"], unique=False)
    op.create_index("ix_varroa_reports_id", "varroa_reports", ["id"], unique=False)
    op.create_index("ix_varroa_reports_latitude", "varroa_reports", ["latitude"], unique=False)
    op.create_index("ix_varroa_reports_longitude", "varroa_reports", ["longitude"], unique=False)


def downgrade() -> None:
    op.drop_index("ix_varroa_reports_longitude", table_name="varroa_reports")
    op.drop_index("ix_varroa_reports_latitude", table_name="varroa_reports")
    op.drop_index("ix_varroa_reports_id", table_name="varroa_reports")
    op.drop_index("ix_varroa_reports_date", table_name="varroa_reports")
    op.drop_table("varroa_reports")

    op.drop_index("ix_treatments_id", table_name="treatments")
    op.drop_index("ix_treatments_date", table_name="treatments")
    op.drop_table("treatments")

    op.drop_index("ix_inspections_id", table_name="inspections")
    op.drop_index("ix_inspections_date", table_name="inspections")
    op.drop_table("inspections")

    op.drop_index("ix_hives_id", table_name="hives")
    op.drop_table("hives")

    op.drop_index("ix_apiaries_longitude", table_name="apiaries")
    op.drop_index("ix_apiaries_latitude", table_name="apiaries")
    op.drop_index("ix_apiaries_id", table_name="apiaries")
    op.drop_table("apiaries")

    op.drop_index("ix_weather_cache_timestamp", table_name="weather_cache")
    op.drop_index("ix_weather_cache_longitude", table_name="weather_cache")
    op.drop_index("ix_weather_cache_latitude", table_name="weather_cache")
    op.drop_index("ix_weather_cache_id", table_name="weather_cache")
    op.drop_table("weather_cache")

    op.drop_index("ix_users_id", table_name="users")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_table("users")

    op.drop_index("ix_alerts_type", table_name="alerts")
    op.drop_index("ix_alerts_severity", table_name="alerts")
    op.drop_index("ix_alerts_id", table_name="alerts")
    op.drop_table("alerts")
