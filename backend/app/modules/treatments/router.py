"""FastAPI routes for treatment operations."""

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.treatments.schemas import TreatmentCreate, TreatmentRead
from app.modules.treatments.service import TreatmentService
from app.modules.users.models import User


router = APIRouter(prefix="/treatments", tags=["treatments"])


@router.post("", response_model=TreatmentRead, status_code=status.HTTP_201_CREATED)
def create_treatment(
    payload: TreatmentCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TreatmentRead:
    """Create a treatment entry for a hive owned by the authenticated user."""
    return TreatmentService(db).create_treatment(payload, user_id=current_user.id)


@router.get("/{hive_id}", response_model=list[TreatmentRead])
def list_hive_treatments(
    hive_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[TreatmentRead]:
    """Return treatment history for one hive owned by the authenticated user."""
    return TreatmentService(db).list_hive_treatments(hive_id, user_id=current_user.id)
