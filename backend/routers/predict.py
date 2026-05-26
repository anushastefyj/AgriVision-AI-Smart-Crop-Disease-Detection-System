"""
==============================================================================
routers/predict.py — Prediction Endpoints
==============================================================================
POST /predict        — Single image disease detection
POST /predict/batch  — Batch of up to 10 images

Both require X-API-Key header.
==============================================================================
"""

import logging
from typing import List

from fastapi import APIRouter, File, HTTPException, UploadFile, Depends
from fastapi.concurrency import run_in_threadpool

from config import get_settings, Settings
from schemas.prediction import (
    PredictionResponse,
    BatchPredictionResponse,
    BatchPredictionItem,
    TopPrediction,
    TeluguTranslation,
)
from utils.predictions import model_manager
from utils.preprocessing import (
    preprocess_image_bytes,
    validate_content_type,
    validate_extension,
)

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/predict", tags=["Prediction"])


# ── Helpers ───────────────────────────────────────────────────────────────────

def _result_to_response(result: dict) -> PredictionResponse:
    """Convert the raw dict from ModelManager.predict() into a PredictionResponse."""
    telugu_data = result.get("telugu", {})

    return PredictionResponse(
        disease=result["disease"],
        crop=result["crop"],
        confidence=result["confidence"],
        severity=result["severity"],
        is_healthy=result["is_healthy"],
        symptoms=result["symptoms"],
        treatment=result["treatment"],
        prevention=result["prevention"],
        organic_remedy=result["organic_remedy"],
        telugu=TeluguTranslation(
            disease_name=telugu_data.get("disease_name", ""),
            crop_name=telugu_data.get("crop_name", ""),
            severity=telugu_data.get("severity", ""),
            treatment=telugu_data.get("treatment", ""),
            prevention=telugu_data.get("prevention", ""),
            organic_remedy=telugu_data.get("organic_remedy", ""),
        ),
        top_predictions=[
            TopPrediction(
                rank=p["rank"],
                class_key=p["class_key"],
                disease=p["disease"],
                confidence=p["confidence"],
            )
            for p in result["top_predictions"]
        ],
        inference_time_ms=result["inference_time_ms"],
        model_version=result["model_version"],
        demo_mode=result["demo_mode"],
    )


async def _read_and_validate(
    file: UploadFile,
    settings: Settings,
) -> bytes:
    """
    Read an UploadFile, validate content-type and size.
    Raises HTTP 400 / 413 on invalid input.
    """
    # Validate MIME type
    if file.content_type and not validate_content_type(file.content_type):
        raise HTTPException(
            status_code=400,
            detail=(
                f"Unsupported file type '{file.content_type}'. "
                f"Accepted: JPEG, PNG, BMP, WebP, TIFF."
            ),
        )

    # Validate extension (belt + braces)
    if file.filename and not validate_extension(file.filename):
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file extension in '{file.filename}'.",
        )

    contents = await file.read()

    # Enforce size limit
    if len(contents) > settings.max_image_bytes:
        raise HTTPException(
            status_code=413,
            detail=(
                f"Image '{file.filename}' is too large "
                f"({len(contents) / 1_048_576:.1f} MB). "
                f"Maximum allowed: {settings.max_image_size_mb} MB."
            ),
        )

    if len(contents) == 0:
        raise HTTPException(status_code=400, detail="Uploaded file is empty.")

    return contents


# ══════════════════════════════════════════════════════════════════════════════
# POST /predict  — Single image
# ══════════════════════════════════════════════════════════════════════════════

@router.post(
    "",
    response_model=PredictionResponse,
    summary="Detect Crop Disease (Single Image)",
    description=(
        "Upload a single leaf image (JPEG / PNG / BMP / WebP, max 5 MB). "
        "Returns the detected disease, confidence score, severity, treatment advice, "
        "prevention tips, organic remedy, Telugu translations, and top-k ranked predictions.\n\n"
        "**Header required:** `X-API-Key: <your-api-key>`"
    ),
    responses={
        200: {"description": "Successful prediction"},
        400: {"description": "Invalid image file or format"},
        401: {"description": "Missing or invalid API key"},
        413: {"description": "Image file too large (> 5 MB)"},
        500: {"description": "Model inference error"},
    },
)
async def predict_single(
    file: UploadFile = File(
        ...,
        description="Leaf image file. Accepted formats: JPEG, PNG, BMP, WebP, TIFF.",
    ),
    settings: Settings = Depends(get_settings),
) -> PredictionResponse:
    """
    **Single image crop disease detection.**

    Steps performed:
    1. Validate MIME type and file size
    2. Decode bytes → RGB PIL Image → resize 224×224
    3. Normalise to [-1, 1] for MobileNetV2
    4. Run TFLite / Keras inference
    5. Return structured JSON with disease info and treatment advice
    """
    # Read + validate upload
    contents = await _read_and_validate(file, settings)

    # Preprocess (CPU-bound → run in thread pool to not block the event loop)
    try:
        img_array = await run_in_threadpool(
            preprocess_image_bytes, contents, settings.img_size
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=f"Image decoding failed: {exc}")

    # Inference
    try:
        result = await run_in_threadpool(model_manager.predict, img_array)
    except Exception as exc:
        logger.exception("Inference error for file '%s': %s", file.filename, exc)
        raise HTTPException(
            status_code=500,
            detail=f"Model inference failed: {exc}. Please try again.",
        )

    logger.info(
        "predict | file=%s | disease=%s | confidence=%.3f | time=%.1f ms",
        file.filename, result["disease"], result["confidence"], result["inference_time_ms"],
    )

    return _result_to_response(result)


# ══════════════════════════════════════════════════════════════════════════════
# POST /predict/batch  — Multiple images
# ══════════════════════════════════════════════════════════════════════════════

@router.post(
    "/batch",
    response_model=BatchPredictionResponse,
    summary="Detect Crop Disease (Batch of Images)",
    description=(
        "Upload 1–10 leaf images in a single request. "
        "Returns an array of predictions, one per image. "
        "Failed images are included with an `error` field instead of predictions.\n\n"
        "**Header required:** `X-API-Key: <your-api-key>`"
    ),
    responses={
        200: {"description": "Batch predictions (may include per-image errors)"},
        400: {"description": "No files submitted or batch size exceeded"},
        401: {"description": "Missing or invalid API key"},
    },
)
async def predict_batch(
    files: List[UploadFile] = File(
        ...,
        description="Leaf image files (max 10 images, each max 5 MB).",
    ),
    settings: Settings = Depends(get_settings),
) -> BatchPredictionResponse:
    """
    **Batch crop disease detection.**

    Submit up to 10 leaf images in one request.
    Each image is processed independently. If one image fails,
    the rest still complete — the failing image gets an `error` field in its result.
    """
    if not files:
        raise HTTPException(status_code=400, detail="No files submitted.")

    if len(files) > settings.max_batch_size:
        raise HTTPException(
            status_code=400,
            detail=(
                f"Too many files ({len(files)}). "
                f"Maximum batch size is {settings.max_batch_size} images."
            ),
        )

    import time as _time
    batch_start = _time.perf_counter()

    predictions: List[BatchPredictionItem] = []
    successful, failed = 0, 0

    for upload_file in files:
        filename = upload_file.filename or "unknown"
        try:
            # Read + validate
            contents = await _read_and_validate(upload_file, settings)

            # Preprocess
            img_array = await run_in_threadpool(
                preprocess_image_bytes, contents, settings.img_size
            )

            # Infer
            result = await run_in_threadpool(model_manager.predict, img_array)

            telugu = result.get("telugu", {})
            predictions.append(
                BatchPredictionItem(
                    filename=filename,
                    disease=result["disease"],
                    crop=result["crop"],
                    confidence=result["confidence"],
                    severity=result["severity"],
                    is_healthy=result["is_healthy"],
                    treatment=result["treatment"],
                    prevention=result["prevention"],
                    telugu_disease_name=telugu.get("disease_name", ""),
                    top_predictions=[
                        TopPrediction(
                            rank=p["rank"],
                            class_key=p["class_key"],
                            disease=p["disease"],
                            confidence=p["confidence"],
                        )
                        for p in result["top_predictions"]
                    ],
                    inference_time_ms=result["inference_time_ms"],
                    error=None,
                )
            )
            successful += 1

            logger.info(
                "batch predict | file=%s | disease=%s | confidence=%.3f",
                filename, result["disease"], result["confidence"],
            )

        except HTTPException as http_exc:
            # Re-raise only if it's a fatal server error (5xx)
            if http_exc.status_code >= 500:
                raise
            # Per-image error — record and continue
            predictions.append(
                BatchPredictionItem(
                    filename=filename,
                    disease="", crop="", confidence=0.0,
                    severity="", is_healthy=False,
                    treatment="", prevention="",
                    telugu_disease_name="",
                    top_predictions=[],
                    inference_time_ms=0.0,
                    error=http_exc.detail,
                )
            )
            failed += 1

        except Exception as exc:
            logger.error("Unexpected error processing '%s': %s", filename, exc)
            predictions.append(
                BatchPredictionItem(
                    filename=filename,
                    disease="", crop="", confidence=0.0,
                    severity="", is_healthy=False,
                    treatment="", prevention="",
                    telugu_disease_name="",
                    top_predictions=[],
                    inference_time_ms=0.0,
                    error=str(exc),
                )
            )
            failed += 1

    total_ms = round((_time.perf_counter() - batch_start) * 1000, 2)

    return BatchPredictionResponse(
        predictions=predictions,
        total_images=len(files),
        successful=successful,
        failed=failed,
        total_inference_time_ms=total_ms,
        model_version=settings.model_version,
        demo_mode=model_manager.demo_mode,
    )
