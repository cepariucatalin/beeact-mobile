"""FastAPI routes for alert retrieval."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.alerts.schemas import AlertRead
from app.modules.alerts.service import AlertService
from app.modules.users.models import User


router = APIRouter(prefix="/alerts", tags=["alerts"])


@router.get("", response_model=list[AlertRead])
def list_alerts(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[AlertRead]:
    """Return the alert feed for authenticated requests."""
    _ = current_user
    return AlertService(db).list_alerts()
