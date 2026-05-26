"""
==============================================================================
routers/health.py — Health Check Endpoint
==============================================================================
GET /health — Public endpoint, no API key required.
Returns server status, model load state, and uptime.
==============================================================================
"""

import time
import logging

from fastapi import APIRouter
from schemas.prediction import HealthResponse

logger = logging.getLogger(__name__)

router = APIRouter(tags=["Health"])

# Record server start time for uptime calculation
_START_TIME = time.time()


@router.get(
    "/health",
    response_model=HealthResponse,
    summary="Health Check",
    description=(
        "Public liveness probe. Returns server status and model load state. "
        "No API key required. Use this to verify the server is running before sending predictions."
    ),
)
async def health_check() -> HealthResponse:
    """
    Returns:
        - **status**: 'healthy' if server is running normally
        - **model_loaded**: True if the ML model is in memory
        - **model_type**: 'tflite', 'keras', or 'demo'
        - **demo_mode**: True when no trained model file was found
        - **uptime_seconds**: Time since the server started
    """
    from utils.predictions import model_manager

    return HealthResponse(
        status="healthy",
        model_version="1.0",
        model_loaded=model_manager.is_loaded,
        model_type=model_manager.model_type,
        demo_mode=model_manager.demo_mode,
        uptime_seconds=round(time.time() - _START_TIME, 1),
    )
