"""Authentication API endpoints."""

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.dependencies import get_current_user, get_db
from app.modules.users.models import User
from app.modules.users.schemas import (
    AuthResponse,
    LoginRequest,
    RefreshTokenRequest,
    TokenPair,
    UserCreate,
    UserRead,
)
from app.modules.users.service import UserService


router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/register", response_model=AuthResponse, status_code=status.HTTP_201_CREATED)
def register(payload: UserCreate, db: Session = Depends(get_db)) -> AuthResponse:
    """Create a new account and return user data plus JWT tokens."""
    return UserService(db).register_user(payload)


@router.post("/login", response_model=AuthResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> AuthResponse:
    """Authenticate a user and return user data plus JWT tokens."""
    return UserService(db).authenticate_user(payload)


@router.post("/refresh", response_model=TokenPair)
def refresh_tokens(
    payload: RefreshTokenRequest,
    db: Session = Depends(get_db),
) -> TokenPair:
    """Exchange a refresh token for a fresh access/refresh pair."""
    return UserService(db).refresh_tokens(payload.refresh_token)


@router.get("/me", response_model=UserRead)
def get_me(current_user: User = Depends(get_current_user)) -> UserRead:
    """Return the currently authenticated user."""
    return current_user
