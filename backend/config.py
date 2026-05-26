"""
==============================================================================
config.py — AgriTech API Configuration
==============================================================================
All settings are read from environment variables with sensible defaults.
Override any value by setting the corresponding env variable or creating a .env file.
==============================================================================
"""

from pydantic_settings import BaseSettings
from functools import lru_cache
from pathlib import Path


class Settings(BaseSettings):
    # ── App Identity ──────────────────────────────────────────────────────────
    app_name: str = "AgriTech Crop Disease Detection API"
    app_version: str = "1.0.0"
    app_description: str = (
        "AI-powered REST API for detecting crop diseases from leaf images. "
        "Supports Cotton, Groundnut, Red Gram, Chilli, and Maize. "
        "Includes treatment advice in English and Telugu."
    )

    # ── Security ─────────────────────────────────────────────────────────────
    # CHANGE this in production via the API_KEY environment variable
    api_key: str = "agritech-dev-key-2024"

    # ── Model Paths ───────────────────────────────────────────────────────────
    # Relative to the backend/ directory. Override via env vars for deployment.
    model_tflite_path: str = "model/crop_disease_model_quantized.tflite"
    model_h5_path: str = "model/crop_disease_model.h5"
    class_labels_path: str = "model/class_labels.json"
    telugu_translations_path: str = "model/telugu_translations.json"

    # ── Image Processing ──────────────────────────────────────────────────────
    img_height: int = 224
    img_width: int = 224
    max_image_size_mb: int = 5          # Hard limit on upload size
    max_batch_size: int = 10            # Max images in a single batch request

    # ── Inference ─────────────────────────────────────────────────────────────
    top_k_predictions: int = 3          # Number of top predictions to return
    model_version: str = "1.0"
    confidence_threshold: float = 0.10  # Minimum confidence to report a class

    # ── CORS ──────────────────────────────────────────────────────────────────
    # Comma-separated list of allowed origins. "*" = allow all (dev mode).
    cors_origins: str = "*"

    # ── Logging ───────────────────────────────────────────────────────────────
    log_level: str = "INFO"
    log_requests: bool = True

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False

    @property
    def img_size(self) -> tuple:
        return (self.img_height, self.img_width)

    @property
    def cors_origins_list(self) -> list:
        if self.cors_origins == "*":
            return ["*"]
        return [o.strip() for o in self.cors_origins.split(",")]

    @property
    def max_image_bytes(self) -> int:
        return self.max_image_size_mb * 1024 * 1024


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Return cached Settings instance (singleton)."""
    return Settings()
