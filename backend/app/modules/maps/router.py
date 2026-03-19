"""FastAPI routes for map-friendly aggregated data."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.maps.service import ApiaryMapPoint, MapsService, VarroaMapSummaryPoint
from app.modules.users.models import User


router = APIRouter(prefix="/map", tags=["maps"])


@router.get("/apiaries", response_model=list[ApiaryMapPoint])
def get_apiary_map(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[ApiaryMapPoint]:
    """Return map points for apiaries owned by the authenticated user."""
    return MapsService(db).get_apiary_map(user_id=current_user.id)


@router.get("/varroa", response_model=list[VarroaMapSummaryPoint])
def get_varroa_map(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[VarroaMapSummaryPoint]:
    """Return varroa map points owned by the authenticated user."""
    return MapsService(db).get_varroa_map(user_id=current_user.id)
