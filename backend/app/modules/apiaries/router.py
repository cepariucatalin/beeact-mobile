"""FastAPI routes for apiary operations."""

from fastapi import APIRouter, Depends, Response, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.users.models import User
from app.modules.apiaries.schemas import ApiaryCreate, ApiaryRead
from app.modules.apiaries.service import ApiaryService


router = APIRouter(prefix="/apiaries", tags=["apiaries"])


@router.get("", response_model=list[ApiaryRead])
def list_apiaries(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[ApiaryRead]:
    """Return all apiaries owned by the authenticated user."""
    return ApiaryService(db).list_apiaries(user_id=current_user.id)


@router.post("", response_model=ApiaryRead, status_code=status.HTTP_201_CREATED)
def create_apiary(
    payload: ApiaryCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ApiaryRead:
    """Create a new apiary for the authenticated user."""
    return ApiaryService(db).create_apiary(payload, user_id=current_user.id)


@router.get("/{apiary_id}", response_model=ApiaryRead)
def get_apiary(
    apiary_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ApiaryRead:
    """Return one apiary if it belongs to the authenticated user."""
    return ApiaryService(db).get_apiary(apiary_id, user_id=current_user.id)


@router.delete("/{apiary_id}", status_code=status.HTTP_204_NO_CONTENT, response_class=Response)
def delete_apiary(
    apiary_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    """Delete one apiary if it belongs to the authenticated user."""
    ApiaryService(db).delete_apiary(apiary_id, user_id=current_user.id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
