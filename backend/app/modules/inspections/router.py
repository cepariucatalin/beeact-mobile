"""FastAPI routes for inspection operations."""

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.inspections.schemas import InspectionCreate, InspectionRead
from app.modules.inspections.service import InspectionService
from app.modules.users.models import User


router = APIRouter(prefix="/inspections", tags=["inspections"])


@router.post("", response_model=InspectionRead, status_code=status.HTTP_201_CREATED)
def create_inspection(
    payload: InspectionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InspectionRead:
    """Create an inspection for a hive owned by the authenticated user."""
    return InspectionService(db).create_inspection(payload, user_id=current_user.id)


@router.get("/{hive_id}", response_model=list[InspectionRead])
def list_hive_inspections(
    hive_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[InspectionRead]:
    """Return inspection history for one hive owned by the authenticated user."""
    return InspectionService(db).list_hive_inspections(hive_id, user_id=current_user.id)
