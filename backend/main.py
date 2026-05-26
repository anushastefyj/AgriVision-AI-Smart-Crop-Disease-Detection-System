"""
==============================================================================
main.py — AgriTech FastAPI Application Entry Point
==============================================================================
Assembles the FastAPI app with:
  • CORS middleware          (for Flutter / web clients)
  • Request logging middleware
  • API key authentication middleware
  • Startup / shutdown events (model loading)
  • All routers mounted
  • Custom exception handlers
==============================================================================
"""

import logging
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from config import get_settings
from routers import health, crops, predict

# ── Logging setup ─────────────────────────────────────────────────────────────
settings = get_settings()

logging.basicConfig(
    level=getattr(logging, settings.log_level.upper(), logging.INFO),
    format="%(asctime)s  %(levelname)-8s  %(name)s  %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger(__name__)


# ── Lifespan: model loading on startup ───────────────────────────────────────
@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Load the ML model and metadata before accepting requests.
    FastAPI lifespan replaces the deprecated @app.on_event("startup").
    """
    logger.info("=" * 60)
    logger.info("  AgriTech Crop Disease Detection API  v%s", settings.app_version)
    logger.info("=" * 60)
    logger.info("Loading model and metadata files…")

    from utils.predictions import model_manager
    model_manager.load(settings)

    if model_manager.demo_mode:
        logger.warning(
            "⚠️  DEMO MODE active — no trained model found. "
            "Place model files in backend/model/ and restart."
        )
    else:
        logger.info("✅ Model ready  (type=%s)", model_manager.model_type)

    logger.info("Server ready → http://localhost:8000")
    logger.info("Swagger UI    → http://localhost:8000/docs")
    logger.info("=" * 60)

    yield  # Server runs here

    logger.info("Shutting down AgriTech API.")


# ── FastAPI app ───────────────────────────────────────────────────────────────
app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description=settings.app_description,
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_tags=[
        {
            "name": "Health",
            "description": "Server and model health check. **No API key required.**",
        },
        {
            "name": "Prediction",
            "description": (
                "Crop disease detection from leaf images. "
                "Returns disease name, confidence, severity, treatment, prevention, "
                "organic remedy, and Telugu translations."
            ),
        },
        {
            "name": "Crops",
            "description": "List of all supported crops and disease classes.",
        },
    ],
)


# ══════════════════════════════════════════════════════════════════════════════
# MIDDLEWARE STACK
# Order matters: CORS → Logger → API Key validator (outer to inner)
# ══════════════════════════════════════════════════════════════════════════════

# 1. CORS — must be first so preflight OPTIONS requests are handled
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
    expose_headers=["X-Inference-Time-Ms", "X-Model-Version"],
)


# 2. Request logger
@app.middleware("http")
async def log_requests(request: Request, call_next):
    """Log each request with method, path, status code, and duration."""
    start = time.perf_counter()
    response = await call_next(request)
    duration_ms = (time.perf_counter() - start) * 1000

    if settings.log_requests:
        logger.info(
            "%s %s  →  %d  (%.1f ms)",
            request.method,
            request.url.path,
            response.status_code,
            duration_ms,
        )

    # Attach inference time to response headers for debugging
    response.headers["X-Response-Time-Ms"] = f"{duration_ms:.1f}"
    response.headers["X-Model-Version"] = settings.model_version
    return response


# 3. API key authentication
# Paths exempt from auth: health check + Swagger UI + OpenAPI schema
_AUTH_EXEMPT_PATHS = {"/health", "/docs", "/redoc", "/openapi.json", "/"}

@app.middleware("http")
async def api_key_middleware(request: Request, call_next):
    """
    Validate the X-API-Key header on all protected routes.
    Returns HTTP 401 if the key is missing or incorrect.
    """
    if request.url.path in _AUTH_EXEMPT_PATHS or request.method == "OPTIONS":
        return await call_next(request)

    api_key = request.headers.get("X-API-Key")
    if not api_key:
        return JSONResponse(
            status_code=401,
            content={
                "error": "Missing API Key",
                "detail": "Include your API key in the X-API-Key request header.",
                "status_code": 401,
            },
        )

    if api_key != settings.api_key:
        return JSONResponse(
            status_code=401,
            content={
                "error": "Invalid API Key",
                "detail": "The provided API key is incorrect.",
                "status_code": 401,
            },
        )

    return await call_next(request)


# ══════════════════════════════════════════════════════════════════════════════
# CUSTOM EXCEPTION HANDLERS
# ══════════════════════════════════════════════════════════════════════════════

@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    """Return all HTTP errors in the standard ErrorResponse envelope."""
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": _status_to_label(exc.status_code),
            "detail": exc.detail,
            "status_code": exc.status_code,
        },
    )


@app.exception_handler(Exception)
async def unhandled_exception_handler(request: Request, exc: Exception):
    """Catch-all for unexpected server errors."""
    logger.exception("Unhandled exception on %s %s: %s", request.method, request.url.path, exc)
    return JSONResponse(
        status_code=500,
        content={
            "error": "Internal Server Error",
            "detail": "An unexpected error occurred. Please try again.",
            "status_code": 500,
        },
    )


def _status_to_label(code: int) -> str:
    return {
        400: "Bad Request",
        401: "Unauthorized",
        403: "Forbidden",
        404: "Not Found",
        413: "Payload Too Large",
        422: "Validation Error",
        429: "Too Many Requests",
        500: "Internal Server Error",
        503: "Service Unavailable",
    }.get(code, f"HTTP Error {code}")


# ══════════════════════════════════════════════════════════════════════════════
# ROOT ENDPOINT
# ══════════════════════════════════════════════════════════════════════════════

@app.get("/", include_in_schema=False)
async def root():
    """API welcome message (no auth required)."""
    return {
        "name": settings.app_name,
        "version": settings.app_version,
        "status": "running",
        "docs": "/docs",
        "health": "/health",
        "description": "AI-powered crop disease detection API for farmers.",
    }


# ══════════════════════════════════════════════════════════════════════════════
# ROUTERS
# ══════════════════════════════════════════════════════════════════════════════

app.include_router(health.router)
app.include_router(crops.router)
app.include_router(predict.router)


# ══════════════════════════════════════════════════════════════════════════════
# ENTRYPOINT  (python main.py)
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,          # Enable hot reload during development
        log_level=settings.log_level.lower(),
    )
