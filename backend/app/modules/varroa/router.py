"""FastAPI routes for varroa reporting and map data."""

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.users.models import User
from app.modules.varroa.schemas import VarroaMapPoint, VarroaReportCreate, VarroaReportRead
from app.modules.varroa.service import VarroaService


router = APIRouter(prefix="/varroa", tags=["varroa"])


@router.post("/report", response_model=VarroaReportRead, status_code=status.HTTP_201_CREATED)
def create_varroa_report(
    payload: VarroaReportCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> VarroaReportRead:
    """Create a varroa report for an apiary owned by the authenticated user."""
    return VarroaService(db).create_report(payload, user_id=current_user.id)


@router.get("/map", response_model=list[VarroaMapPoint])
def get_varroa_map(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[VarroaMapPoint]:
    """Return heatmap points derived from the authenticated user's varroa reports."""
    return VarroaService(db).get_heatmap(user_id=current_user.id)
