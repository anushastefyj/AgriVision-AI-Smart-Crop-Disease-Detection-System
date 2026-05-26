"""
==============================================================================
utils/preprocessing.py — Image Preprocessing for MobileNetV2
==============================================================================
Converts raw image bytes (from HTTP upload) into a normalised numpy array
ready for model inference.

MobileNetV2 expects:
  • Shape : (1, 224, 224, 3)   — batch_size=1, RGB
  • Range : [-1.0, 1.0]        — via (pixel/127.5) - 1.0
==============================================================================
"""

import io
import logging
from typing import Tuple

import numpy as np
from PIL import Image, UnidentifiedImageError

logger = logging.getLogger(__name__)

# Allowed MIME types and extensions
ALLOWED_CONTENT_TYPES = {
    "image/jpeg", "image/jpg", "image/png",
    "image/bmp", "image/webp", "image/tiff",
}
ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".tiff"}


# ── Validation ────────────────────────────────────────────────────────────────

def validate_content_type(content_type: str) -> bool:
    """Return True if the MIME type is an accepted image format."""
    return content_type.lower().split(";")[0].strip() in ALLOWED_CONTENT_TYPES


def validate_extension(filename: str) -> bool:
    """Return True if the filename has an accepted image extension."""
    return any(filename.lower().endswith(ext) for ext in ALLOWED_EXTENSIONS)


# ── Preprocessing ─────────────────────────────────────────────────────────────

def preprocess_image_bytes(
    image_bytes: bytes,
    target_size: Tuple[int, int] = (224, 224),
) -> np.ndarray:
    """
    Convert raw image bytes to a MobileNetV2-ready numpy array.

    Pipeline:
        bytes → PIL Image → RGB → resize (LANCZOS) → float32 → normalise [-1,1]
        → add batch dim → shape (1, H, W, 3)

    Args:
        image_bytes:  Raw bytes from the uploaded image file.
        target_size:  (height, width) to resize to. Default: (224, 224).

    Returns:
        numpy float32 array of shape (1, H, W, 3), values in [-1, 1].

    Raises:
        ValueError: If the bytes cannot be decoded as a valid image.
    """
    try:
        img = Image.open(io.BytesIO(image_bytes))
    except (UnidentifiedImageError, Exception) as exc:
        raise ValueError(f"Cannot decode image: {exc}") from exc

    # Ensure 3-channel RGB — handles RGBA, grayscale, palette images
    img = img.convert("RGB")

    # Resize to MobileNetV2 input size using high-quality downsampling
    img = img.resize(target_size, Image.LANCZOS)

    # Convert to float32 numpy array [0, 255]
    arr = np.array(img, dtype=np.float32)

    # MobileNetV2 normalisation: [0, 255] → [-1, 1]
    arr = (arr / 127.5) - 1.0

    # Add batch dimension: (H, W, 3) → (1, H, W, 3)
    return arr[np.newaxis, ...]


def preprocess_pil_image(
    pil_image: Image.Image,
    target_size: Tuple[int, int] = (224, 224),
) -> np.ndarray:
    """
    Preprocess an already-opened PIL Image (for testing utilities).
    Returns float32 numpy array of shape (1, H, W, 3), values in [-1, 1].
    """
    img = pil_image.convert("RGB").resize(target_size, Image.LANCZOS)
    arr = np.array(img, dtype=np.float32)
    arr = (arr / 127.5) - 1.0
    return arr[np.newaxis, ...]


def denormalize_for_display(arr: np.ndarray) -> np.ndarray:
    """
    Reverse MobileNetV2 normalisation for visualization purposes only.
    Input : float32 array in [-1, 1], shape (H, W, 3) or (1, H, W, 3)
    Output: uint8 array in [0, 255]
    """
    arr = (arr + 1.0) * 127.5
    return np.clip(arr, 0, 255).astype(np.uint8)
