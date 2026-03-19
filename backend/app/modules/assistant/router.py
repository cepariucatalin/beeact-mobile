"""Routes for BeeACT AI field assistant."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.assistant.schemas import (
    AssistantQuestionCreate,
    AssistantReplyRead,
    InspectionDraftRead,
    InspectionDraftRequest,
    OperationsCopilotReplyRead,
    OperationsCopilotRequest,
)
from app.modules.assistant.service import AssistantService
from app.modules.users.models import User


router = APIRouter(prefix="/assistant", tags=["assistant"])


@router.post("/hive/{hive_id}", response_model=AssistantReplyRead)
def ask_hive_assistant(
    hive_id: int,
    payload: AssistantQuestionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AssistantReplyRead:
    """Answer a contextual question about one hive owned by the authenticated user."""
    return AssistantService(db).ask_hive_question(
        hive_id=hive_id,
        user_id=current_user.id,
        question=payload.question,
        locale=payload.locale,
    )


@router.post("/operations", response_model=OperationsCopilotReplyRead)
def ask_operations_copilot(
    payload: OperationsCopilotRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> OperationsCopilotReplyRead:
    """Return an operational summary with priorities across the user's apiaries."""
    return AssistantService(db).ask_operations_copilot(
        user_id=current_user.id,
        locale=payload.locale,
    )


@router.post("/inspection-draft/hive/{hive_id}", response_model=InspectionDraftRead)
def create_inspection_draft(
    hive_id: int,
    payload: InspectionDraftRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InspectionDraftRead:
    """Turn free-form field notes into a structured inspection draft."""
    return AssistantService(db).draft_inspection_from_notes(
        hive_id=hive_id,
        user_id=current_user.id,
        notes=payload.notes,
        locale=payload.locale,
    )
