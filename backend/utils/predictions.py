"""
==============================================================================
utils/predictions.py — Model Manager & Inference Engine
==============================================================================
Implements a singleton ModelManager that:
  1. Loads the trained model once at application startup (startup event)
  2. Supports TFLite (preferred — small, fast) and Keras .h5 (fallback)
  3. Falls back to DEMO MODE if no model file exists (returns realistic
     mock data so the API can be tested before training completes)
  4. Exposes a predict() method returning a fully structured result dict
     ready to be serialised as PredictionResponse
==============================================================================
"""

import json
import logging
import time
from pathlib import Path
from typing import Dict, List, Optional, Any

import numpy as np

logger = logging.getLogger(__name__)


# ══════════════════════════════════════════════════════════════════════════════
# SEVERITY CALCULATION
# ══════════════════════════════════════════════════════════════════════════════

def _compute_severity(base_severity: str, confidence: float, is_healthy: bool) -> str:
    """
    Determine display severity from the base severity level + confidence score.

    Logic:
      • Healthy plants → "None"
      • High-base disease:   confidence ≥ 0.70 → "High", ≥ 0.40 → "Medium", else "Low"
      • Medium-base disease: confidence ≥ 0.70 → "Medium", else "Low"
      • Low-base disease:    always "Low"
    """
    if is_healthy or base_severity == "None":
        return "None"

    if base_severity == "High":
        if confidence >= 0.70:
            return "High"
        elif confidence >= 0.40:
            return "Medium"
        else:
            return "Low"
    elif base_severity == "Medium":
        if confidence >= 0.70:
            return "Medium"
        else:
            return "Low"
    else:
        return "Low"


# ══════════════════════════════════════════════════════════════════════════════
# MODEL MANAGER
# ══════════════════════════════════════════════════════════════════════════════

class ModelManager:
    """
    Singleton wrapper around the TFLite / Keras inference model.

    Attributes:
        is_loaded    : True if a real model is loaded.
        demo_mode    : True when no model file was found (mock predictions).
        model_type   : "tflite" | "keras" | "demo"
    """

    def __init__(self):
        self._interpreter = None      # TFLite interpreter
        self._keras_model = None      # Keras model (fallback)
        self._input_details = None
        self._output_details = None

        self.is_loaded: bool = False
        self.demo_mode: bool = False
        self.model_type: str = "none"

        # Disease metadata (loaded from JSON)
        self._class_labels: Dict[str, Any] = {}
        self._telugu: Dict[str, Any] = {}
        self._class_names: List[str] = []

        # Settings (injected on load)
        self._settings = None

    # ── Loading ───────────────────────────────────────────────────────────────

    def load(self, settings=None) -> None:
        """
        Load the model and metadata files.
        Call this once from the FastAPI startup event.
        """
        if settings is None:
            from config import get_settings
            settings = get_settings()
        self._settings = settings

        self._load_metadata()
        self._load_model()

    def _load_metadata(self) -> None:
        """Load class_labels.json and telugu_translations.json."""
        labels_path = Path(self._settings.class_labels_path)
        if labels_path.exists():
            with open(labels_path, encoding="utf-8") as fh:
                self._class_labels = json.load(fh)
            self._class_names = list(self._class_labels.keys())
            logger.info("Loaded %d class labels from %s", len(self._class_names), labels_path)
        else:
            logger.error("class_labels.json not found at %s", labels_path)

        telugu_path = Path(self._settings.telugu_translations_path)
        if telugu_path.exists():
            with open(telugu_path, encoding="utf-8") as fh:
                self._telugu = json.load(fh)
            logger.info("Loaded Telugu translations from %s", telugu_path)
        else:
            logger.warning("telugu_translations.json not found at %s", telugu_path)

    def _load_model(self) -> None:
        """
        Try loading TFLite → Keras .h5 → demo mode (in that priority order).
        """
        # ── Attempt 1: TFLite ─────────────────────────────────────────────────
        tflite_path = Path(self._settings.model_tflite_path)
        if tflite_path.exists():
            try:
                import tensorflow as tf
                self._interpreter = tf.lite.Interpreter(model_path=str(tflite_path))
                self._interpreter.allocate_tensors()
                self._input_details  = self._interpreter.get_input_details()
                self._output_details = self._interpreter.get_output_details()
                self.is_loaded = True
                self.demo_mode = False
                self.model_type = "tflite"
                logger.info("✅ TFLite model loaded from %s", tflite_path)
                return
            except Exception as exc:
                logger.error("Failed to load TFLite model: %s", exc)

        # ── Attempt 2: Keras .h5 ──────────────────────────────────────────────
        h5_path = Path(self._settings.model_h5_path)
        if h5_path.exists():
            try:
                import tensorflow as tf
                self._keras_model = tf.keras.models.load_model(str(h5_path))
                self.is_loaded = True
                self.demo_mode = False
                self.model_type = "keras"
                logger.info("✅ Keras model loaded from %s", h5_path)
                return
            except Exception as exc:
                logger.error("Failed to load Keras model: %s", exc)

        # ── Fallback: Demo mode ───────────────────────────────────────────────
        logger.warning(
            "⚠️  No model file found at '%s' or '%s'. "
            "Running in DEMO MODE — predictions are simulated.",
            tflite_path, h5_path,
        )
        self.is_loaded = False
        self.demo_mode = True
        self.model_type = "demo"

    # ── Inference ─────────────────────────────────────────────────────────────

    def _run_tflite(self, img_array: np.ndarray) -> np.ndarray:
        """Run TFLite interpreter and return softmax probability array."""
        # Cast to the expected dtype (float32 for standard, uint8 for quantised)
        input_dtype = self._input_details[0]["dtype"]
        tensor = img_array.astype(input_dtype)
        self._interpreter.set_tensor(self._input_details[0]["index"], tensor)
        self._interpreter.invoke()
        output = self._interpreter.get_tensor(self._output_details[0]["index"])
        return output[0]   # shape: (num_classes,)

    def _run_keras(self, img_array: np.ndarray) -> np.ndarray:
        """Run Keras model and return softmax probability array."""
        probs = self._keras_model.predict(img_array, verbose=0)
        return probs[0]    # shape: (num_classes,)

    def _run_demo(self) -> np.ndarray:
        """
        Generate a realistic-looking demo probability distribution.
        Always returns 'Cotton__Bollworm' as the top prediction.
        """
        num_classes = len(self._class_names) if self._class_names else 20
        probs = np.random.dirichlet(np.ones(num_classes) * 0.3)
        # Boost first class to look like a strong prediction
        probs[0] = 0.85
        probs[1:] = probs[1:] * 0.15 / probs[1:].sum()
        return probs.astype(np.float32)

    def predict(self, img_array: np.ndarray) -> Dict[str, Any]:
        """
        Run inference on a preprocessed image and build the full result dict.

        Args:
            img_array: float32 numpy array, shape (1, 224, 224, 3), range [-1, 1].

        Returns:
            Dictionary matching the PredictionResponse schema.
        """
        t0 = time.perf_counter()

        if self.demo_mode or not self._class_names:
            probs = self._run_demo()
        elif self.model_type == "tflite":
            probs = self._run_tflite(img_array)
        elif self.model_type == "keras":
            probs = self._run_keras(img_array)
        else:
            probs = self._run_demo()

        inference_ms = (time.perf_counter() - t0) * 1000

        # ── Build top-k predictions list ──────────────────────────────────────
        top_k = self._settings.top_k_predictions if self._settings else 3
        top_indices = np.argsort(probs)[::-1][:top_k]

        top_predictions = []
        for rank, idx in enumerate(top_indices, start=1):
            cls_key = self._class_names[idx] if idx < len(self._class_names) else f"class_{idx}"
            label_info = self._class_labels.get(cls_key, {})
            top_predictions.append({
                "rank": rank,
                "class_key": cls_key,
                "disease": label_info.get("display_name", cls_key.replace("__", " ")),
                "confidence": float(probs[idx]),
            })

        # ── Extract best prediction ───────────────────────────────────────────
        best_idx = int(top_indices[0])
        best_key = self._class_names[best_idx] if best_idx < len(self._class_names) else "Unknown"
        best_conf = float(probs[best_idx])
        label = self._class_labels.get(best_key, {})
        telugu = self._telugu.get(best_key, {})

        # Severity
        severity = _compute_severity(
            label.get("severity_base", "Medium"),
            best_conf,
            label.get("is_healthy", False),
        )

        return {
            "disease":          label.get("display_name", best_key.replace("__", " ")),
            "crop":             label.get("crop", best_key.split("__")[0]),
            "confidence":       round(best_conf, 4),
            "severity":         severity,
            "is_healthy":       label.get("is_healthy", False),
            "symptoms":         label.get("symptoms", "N/A"),
            "treatment":        label.get("treatment", "Consult a local agronomist."),
            "prevention":       label.get("prevention", "Follow standard crop management."),
            "organic_remedy":   label.get("organic_remedy", "N/A"),
            "telugu": {
                "disease_name":  telugu.get("disease_name", ""),
                "crop_name":     telugu.get("crop_name", ""),
                "severity":      telugu.get("severity", ""),
                "treatment":     telugu.get("treatment", ""),
                "prevention":    telugu.get("prevention", ""),
                "organic_remedy": telugu.get("organic_remedy", ""),
            },
            "top_predictions":  top_predictions,
            "inference_time_ms": round(inference_ms, 2),
            "model_version":    self._settings.model_version if self._settings else "1.0",
            "demo_mode":        self.demo_mode,
        }


# ── Global singleton ──────────────────────────────────────────────────────────
# Instantiated once at module import; loaded on FastAPI startup event.
model_manager = ModelManager()
