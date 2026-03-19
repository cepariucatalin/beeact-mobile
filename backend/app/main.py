"""Application entrypoint.

This module creates the FastAPI app, configures middleware,
and registers all API routers under `/api/v1`.
"""

from fastapi import FastAPI
from fastapi import status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import RedirectResponse

from app.config import get_settings
from app.core.logging import configure_logging
from app.core.rate_limiter import RateLimitMiddleware
from app.modules.assistant.router import router as assistant_router
from app.modules.alerts.router import router as alerts_router
from app.modules.apiaries.router import router as apiaries_router
from app.modules.hives.router import router as hives_router
from app.modules.inspections.router import router as inspections_router
from app.modules.maps.router import router as maps_router
from app.modules.treatments.router import router as treatments_router
from app.modules.users.auth_router import router as auth_router
from app.modules.varroa.router import router as varroa_router


configure_logging()
settings = get_settings()

app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.add_middleware(RateLimitMiddleware, settings=settings)

api_router_prefix = "/api/v1"
app.include_router(auth_router, prefix=api_router_prefix)
app.include_router(assistant_router, prefix=api_router_prefix)
app.include_router(apiaries_router, prefix=api_router_prefix)
app.include_router(hives_router, prefix=api_router_prefix)
app.include_router(inspections_router, prefix=api_router_prefix)
app.include_router(treatments_router, prefix=api_router_prefix)
app.include_router(varroa_router, prefix=api_router_prefix)
app.include_router(alerts_router, prefix=api_router_prefix)
app.include_router(maps_router, prefix=api_router_prefix)


@app.get("/health", tags=["system"])
async def healthcheck() -> dict[str, str]:
    """Simple health endpoint used by containers and external monitors."""
    return {"status": "ok"}


@app.get("/", include_in_schema=False)
async def root() -> RedirectResponse:
    """Redirect the bare root URL to the interactive API docs."""
    return RedirectResponse(url="/docs", status_code=status.HTTP_307_TEMPORARY_REDIRECT)
