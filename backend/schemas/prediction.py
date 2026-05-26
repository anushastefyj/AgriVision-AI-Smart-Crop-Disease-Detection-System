"""
==============================================================================
schemas/prediction.py — Pydantic Request & Response Models
==============================================================================
Defines the data shapes for all API endpoints. FastAPI uses these for:
  • Automatic request validation
  • Response serialization
  • Swagger UI documentation
==============================================================================
"""

from pydantic import BaseModel, Field
from typing import List, Optional, Dict, Any


# ── Sub-models ───────────────────────────────────────────────────────────────

class TopPrediction(BaseModel):
    """A single ranked prediction entry."""
    rank: int = Field(..., description="Prediction rank (1 = most likely)", example=1)
    class_key: str = Field(..., description="Internal class identifier", example="Cotton__Bollworm")
    disease: str = Field(..., description="Human-readable disease name", example="Cotton Bollworm")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Confidence score [0,1]", example=0.924)


class TeluguTranslation(BaseModel):
    """Telugu-language translation of diagnosis and advice."""
    disease_name: str = Field(..., description="Disease name in Telugu")
    crop_name: str = Field(..., description="Crop name in Telugu")
    severity: str = Field(..., description="Severity level in Telugu")
    treatment: str = Field(..., description="Treatment advice in Telugu")
    prevention: str = Field(..., description="Prevention tips in Telugu")
    organic_remedy: Optional[str] = Field(None, description="Organic remedy in Telugu")


# ── Main response models ──────────────────────────────────────────────────────

class PredictionResponse(BaseModel):
    """Response for POST /predict (single image)."""

    # Core result
    disease: str = Field(
        ..., description="Detected disease name", example="Cotton Bollworm"
    )
    crop: str = Field(
        ..., description="Affected crop name", example="Cotton"
    )
    confidence: float = Field(
        ..., ge=0.0, le=1.0,
        description="Model confidence score (0–1)", example=0.924
    )
    severity: str = Field(
        ..., description="Estimated severity: High / Medium / Low / None",
        example="High"
    )
    is_healthy: bool = Field(
        ..., description="True if the plant appears healthy", example=False
    )

    # Actionable advice
    symptoms: str = Field(..., description="Typical symptoms to look for")
    treatment: str = Field(..., description="Recommended treatment steps")
    prevention: str = Field(..., description="Prevention measures")
    organic_remedy: str = Field(..., description="Organic / natural remedy")

    # Telugu section (always included)
    telugu: TeluguTranslation = Field(..., description="Advice in Telugu language")

    # Ranked alternatives
    top_predictions: List[TopPrediction] = Field(
        ..., description="Top-k ranked predictions from the model"
    )

    # Meta
    inference_time_ms: float = Field(
        ..., description="Model inference time in milliseconds", example=45.2
    )
    model_version: str = Field(
        ..., description="Model version used", example="1.0"
    )
    demo_mode: bool = Field(
        False, description="True when no trained model is found — returns demo data"
    )

    class Config:
        json_schema_extra = {
            "example": {
                "disease": "Cotton Bollworm",
                "crop": "Cotton",
                "confidence": 0.924,
                "severity": "High",
                "is_healthy": False,
                "symptoms": "Bored holes in bolls, frass at entry points",
                "treatment": "Apply Chlorpyrifos 20EC at 2ml/litre of water.",
                "prevention": "Deploy pheromone traps; plant Bt-cotton varieties.",
                "organic_remedy": "Spray Neem Seed Kernel Extract (NSKE) 5%.",
                "telugu": {
                    "disease_name": "పత్తి బొంగురు పురుగు",
                    "crop_name": "పత్తి",
                    "severity": "అధికం",
                    "treatment": "క్లోర్పిరిఫాస్ 20EC 2ml/లీటరు నీటికి చల్లాలి.",
                    "prevention": "పంట మార్పిడి చేయండి.",
                    "organic_remedy": "NSKE 5% చల్లండి."
                },
                "top_predictions": [
                    {"rank": 1, "class_key": "Cotton__Bollworm",
                     "disease": "Cotton Bollworm", "confidence": 0.924},
                    {"rank": 2, "class_key": "Cotton__Aphids",
                     "disease": "Cotton Aphids", "confidence": 0.051}
                ],
                "inference_time_ms": 45.2,
                "model_version": "1.0",
                "demo_mode": False
            }
        }


class BatchPredictionItem(BaseModel):
    """Single image result within a batch response."""
    filename: str = Field(..., description="Original uploaded filename")
    disease: str
    crop: str
    confidence: float = Field(..., ge=0.0, le=1.0)
    severity: str
    is_healthy: bool
    treatment: str
    prevention: str
    telugu_disease_name: str = Field(..., description="Disease name in Telugu")
    top_predictions: List[TopPrediction]
    inference_time_ms: float
    error: Optional[str] = Field(None, description="Set if this image failed processing")


class BatchPredictionResponse(BaseModel):
    """Response for POST /predict/batch."""
    predictions: List[BatchPredictionItem]
    total_images: int = Field(..., description="Number of images submitted")
    successful: int = Field(..., description="Number of successfully processed images")
    failed: int = Field(..., description="Number of images that failed processing")
    total_inference_time_ms: float
    model_version: str
    demo_mode: bool = False


# ── Health & info models ──────────────────────────────────────────────────────

class HealthResponse(BaseModel):
    """Response for GET /health."""
    status: str = Field(..., example="healthy")
    model_version: str = Field(..., example="1.0")
    model_loaded: bool = Field(..., description="True if ML model is loaded in memory")
    model_type: str = Field(..., description="tflite | keras | demo", example="tflite")
    demo_mode: bool = Field(..., description="True when no trained model found")
    uptime_seconds: float


class DiseaseInfo(BaseModel):
    """Disease entry within GET /crops response."""
    class_key: str
    display_name: str
    is_healthy: bool
    severity_base: str


class CropInfo(BaseModel):
    """Crop entry within GET /crops response."""
    crop: str
    diseases: List[DiseaseInfo]
    total_classes: int


class CropsResponse(BaseModel):
    """Response for GET /crops."""
    crops: List[CropInfo]
    total_crops: int
    total_classes: int
    supported_image_formats: List[str]
    max_image_size_mb: int


# ── Error model ───────────────────────────────────────────────────────────────

class ErrorResponse(BaseModel):
    """Standard error envelope returned on 4xx/5xx responses."""
    error: str = Field(..., description="Error type / category")
    detail: str = Field(..., description="Human-readable error message")
    status_code: int
