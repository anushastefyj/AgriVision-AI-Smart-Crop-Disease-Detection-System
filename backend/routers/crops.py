"""
==============================================================================
routers/crops.py — Supported Crops & Diseases Endpoint
==============================================================================
GET /crops — Returns a structured list of all supported crops and their
disease classes. Requires API key.
==============================================================================
"""

import logging
from fastapi import APIRouter, Depends
from schemas.prediction import CropsResponse, CropInfo, DiseaseInfo
from utils.predictions import model_manager
from utils.preprocessing import ALLOWED_EXTENSIONS
from config import get_settings, Settings

logger = logging.getLogger(__name__)

router = APIRouter(tags=["Crops"])


@router.get(
    "/crops",
    response_model=CropsResponse,
    summary="Supported Crops & Diseases",
    description=(
        "Returns a structured list of all 5 supported crops and their 20 disease/healthy classes. "
        "Requires X-API-Key header."
    ),
)
async def get_crops(settings: Settings = Depends(get_settings)) -> CropsResponse:
    """
    Returns all crops the model can classify, grouped by crop.

    Each entry includes:
    - **class_key**: Internal identifier used in prediction responses
    - **display_name**: Human-readable disease name
    - **is_healthy**: True if this class represents a healthy plant
    - **severity_base**: Expected severity level (High / Medium / None)
    """
    labels = model_manager._class_labels

    # Group classes by crop name
    crops_dict: dict = {}
    for class_key, info in labels.items():
        crop_name = info.get("crop", "Unknown")
        if crop_name not in crops_dict:
            crops_dict[crop_name] = []
        crops_dict[crop_name].append(
            DiseaseInfo(
                class_key=class_key,
                display_name=info.get("display_name", class_key),
                is_healthy=info.get("is_healthy", False),
                severity_base=info.get("severity_base", "Unknown"),
            )
        )

    crop_list = [
        CropInfo(
            crop=crop_name,
            diseases=diseases,
            total_classes=len(diseases),
        )
        for crop_name, diseases in crops_dict.items()
    ]

    return CropsResponse(
        crops=crop_list,
        total_crops=len(crop_list),
        total_classes=sum(c.total_classes for c in crop_list),
        supported_image_formats=sorted(ALLOWED_EXTENSIONS),
        max_image_size_mb=settings.max_image_size_mb,
    )
