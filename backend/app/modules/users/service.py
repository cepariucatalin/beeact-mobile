from __future__ import annotations

"""User and authentication business logic."""

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.auth import create_access_token, create_refresh_token, decode_refresh_token
from app.core.security import hash_password
from app.core.security import verify_password
from app.modules.users.models import User
from app.modules.users.schemas import AuthResponse, LoginRequest, TokenPair, UserCreate


class UserService:
    """Handle registration, login, token refresh, and user lookup."""

    def __init__(self, db: Session) -> None:
        self.db = db

    def create_user(self, payload: UserCreate) -> User:
        """Create a new user after checking for duplicate email addresses."""
        existing_user = self.get_user_by_email(payload.email)
        if existing_user is not None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Email is already registered",
            )

        user = User(
            email=payload.email,
            password_hash=hash_password(payload.password),
            name=payload.name,
            country=payload.country,
        )
        self.db.add(user)
        self.db.commit()
        self.db.refresh(user)
        return user

    def get_user_by_email(self, email: str) -> User | None:
        """Return a user by email or `None` if it does not exist."""
        stmt = select(User).where(User.email == email)
        return self.db.scalar(stmt)

    def authenticate_user(self, payload: LoginRequest) -> AuthResponse:
        """Validate credentials and return the authenticated user with tokens."""
        user = self.get_user_by_email(payload.email)
        if user is None or not verify_password(payload.password, user.password_hash):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid email or password",
            )

        return AuthResponse(
            user=user,
            tokens=TokenPair(
                access_token=create_access_token(str(user.id)),
                refresh_token=create_refresh_token(str(user.id)),
            ),
        )

    def register_user(self, payload: UserCreate) -> AuthResponse:
        """Register a user and immediately issue JWT tokens."""
        user = self.create_user(payload)
        return AuthResponse(
            user=user,
            tokens=TokenPair(
                access_token=create_access_token(str(user.id)),
                refresh_token=create_refresh_token(str(user.id)),
            ),
        )

    def refresh_tokens(self, refresh_token: str) -> TokenPair:
        """Issue a fresh token pair from a valid refresh token."""
        payload = decode_refresh_token(refresh_token)
        subject = payload.get("sub")
        if subject is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid token subject",
            )

        user = self.db.get(User, int(subject))
        if user is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="User not found",
            )

        return TokenPair(
            access_token=create_access_token(str(user.id)),
            refresh_token=create_refresh_token(str(user.id)),
        )
