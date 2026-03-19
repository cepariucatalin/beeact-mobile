"""Very small in-memory rate limiter middleware.

Useful as a basic safeguard in development and simple deployments.
For larger production systems, this should be replaced by a shared
store-backed limiter, typically using Redis.
"""

import time
from collections import defaultdict, deque

from fastapi import HTTPException, Request, status
from starlette.middleware.base import BaseHTTPMiddleware

from app.config import Settings


class RateLimitMiddleware(BaseHTTPMiddleware):
    """Limit request bursts per client IP inside a sliding time window."""
    def __init__(self, app, settings: Settings) -> None:  # type: ignore[no-untyped-def]
        super().__init__(app)
        self.settings = settings
        self.requests: dict[str, deque[float]] = defaultdict(deque)

    async def dispatch(self, request: Request, call_next):  # type: ignore[no-untyped-def]
        if not self.settings.rate_limit_enabled:
            return await call_next(request)

        client_ip = request.client.host if request.client else "unknown"
        now = time.time()
        window = self.settings.rate_limit_window_seconds
        bucket = self.requests[client_ip]

        while bucket and bucket[0] <= now - window:
            bucket.popleft()

        if len(bucket) >= self.settings.rate_limit_requests:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="Rate limit exceeded",
            )

        bucket.append(now)
        return await call_next(request)
