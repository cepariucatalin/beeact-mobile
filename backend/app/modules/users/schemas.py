from __future__ import annotations

"""Pydantic schemas for user and authentication flows."""

from datetime import datetime

from pydantic import BaseModel, EmailStr, Field


class UserCreate(BaseModel):
    """Payload used when creating a new user account."""
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    name: str = Field(min_length=1, max_length=255)
    country: str | None = Field(default=None, max_length=100)


class UserRead(BaseModel):
    """Public user representation returned by the API."""
    id: int
    email: EmailStr
    name: str
    country: str | None
    created_at: datetime

    model_config = {"from_attributes": True}


class LoginRequest(BaseModel):
    """Credentials required to authenticate an existing user."""
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)


class TokenPair(BaseModel):
    """JWT token pair returned after successful authentication."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class AuthResponse(BaseModel):
    """Authentication response containing user info and JWT tokens."""
    user: UserRead
    tokens: TokenPair


class RefreshTokenRequest(BaseModel):
    """Payload used to exchange a refresh token for a new token pair."""
    refresh_token: str
