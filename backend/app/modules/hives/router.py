from __future__ import annotations

"""FastAPI routes for hive operations."""

from fastapi import APIRouter, Depends, Query, Response, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.users.models import User
from app.modules.hives.schemas import HiveCreate, HiveRead
from app.modules.hives.service import HiveService


router = APIRouter(prefix="/hives", tags=["hives"])


@router.get("", response_model=list[HiveRead])
def list_hives(
    apiary_id: int | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[HiveRead]:
    """Return hives visible to the authenticated user."""
    return HiveService(db).list_hives(user_id=current_user.id, apiary_id=apiary_id)


@router.post("", response_model=HiveRead, status_code=status.HTTP_201_CREATED)
def create_hive(
    payload: HiveCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> HiveRead:
    """Create a hive in an apiary owned by the authenticated user."""
    return HiveService(db).create_hive(payload, user_id=current_user.id)


@router.get("/{hive_id}", response_model=HiveRead)
def get_hive(
    hive_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> HiveRead:
    """Return one hive if it belongs to the authenticated user."""
    return HiveService(db).get_hive(hive_id, user_id=current_user.id)


@router.delete("/{hive_id}", status_code=status.HTTP_204_NO_CONTENT, response_class=Response)
def delete_hive(
    hive_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    """Delete one hive if it belongs to the authenticated user."""
    HiveService(db).delete_hive(hive_id, user_id=current_user.id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
