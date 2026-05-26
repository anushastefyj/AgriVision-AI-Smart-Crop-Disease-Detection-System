"""
==============================================================================
data_preprocessing.py
Crop Disease Detection - Image Preprocessing & Augmentation Utilities
==============================================================================

This module provides all image preprocessing functions needed to:
  - Load and validate images from disk
  - Normalize pixel values for MobileNetV2
  - Apply data augmentation for training robustness
  - Build efficient tf.data pipelines
  - Map local folder names to standardized class labels

Usage:
    from data_preprocessing import build_dataset, CLASS_NAMES, preprocess_image

==============================================================================
"""

import os
import json
import logging
from pathlib import Path
from typing import List, Tuple, Dict, Optional, Union

import numpy as np
import tensorflow as tf
from tensorflow.keras.preprocessing.image import ImageDataGenerator
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
from PIL import Image, UnidentifiedImageError

# ── Logging Setup ────────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger(__name__)

# ══════════════════════════════════════════════════════════════════════════════
# GLOBAL CONSTANTS
# ══════════════════════════════════════════════════════════════════════════════

IMG_SIZE: Tuple[int, int] = (224, 224)   # MobileNetV2 native input size
BATCH_SIZE: int = 32
AUTOTUNE = tf.data.AUTOTUNE

# 20 target classes  (5 crops × 4 conditions: 3 diseases + 1 healthy each)
CLASS_NAMES: List[str] = [
    # Cotton (4 disease + 1 healthy)
    "Cotton__Bollworm",
    "Cotton__Aphids",
    "Cotton__Yellow_Vein_Mosaic",
    "Cotton__Healthy",
    # Groundnut
    "Groundnut__Tikka_Disease",
    "Groundnut__Rust",
    "Groundnut__Leaf_Spot",
    "Groundnut__Healthy",
    # Red Gram
    "RedGram__Wilt",
    "RedGram__Anthracnose",
    "RedGram__Leaf_Curl",
    "RedGram__Healthy",
    # Chilli
    "Chilli__Powdery_Mildew",
    "Chilli__Tuta_Absoluta",
    "Chilli__Anthracnose",
    "Chilli__Healthy",
    # Maize
    "Maize__Turcicum_Leaf_Blight",
    "Maize__Downy_Mildew",
    "Maize__Rust",
    "Maize__Healthy",
]

NUM_CLASSES: int = len(CLASS_NAMES)      # 20  (4 per crop × 5 crops)
CLASS_INDEX: Dict[str, int] = {name: idx for idx, name in enumerate(CLASS_NAMES)}

# PlantVillage folder → our class label mapping
# Adjust or extend these keys if your downloaded dataset uses different names.
FOLDER_TO_CLASS: Dict[str, str] = {
    # ── Cotton ────────────────────────────────────────────────────────────────
    "Cotton___Bollworm":                      "Cotton__Bollworm",
    "Cotton___Aphids":                        "Cotton__Aphids",
    "Cotton___Yellow_Vein_Mosaic":            "Cotton__Yellow_Vein_Mosaic",
    "Cotton___Healthy":                       "Cotton__Healthy",
    "Cotton___healthy":                       "Cotton__Healthy",
    # ── Groundnut ─────────────────────────────────────────────────────────────
    "Groundnut___Tikka_Disease":              "Groundnut__Tikka_Disease",
    "Groundnut___Rust":                       "Groundnut__Rust",
    "Groundnut___Leaf_Spot":                  "Groundnut__Leaf_Spot",
    "Groundnut___Healthy":                    "Groundnut__Healthy",
    "Groundnut___healthy":                    "Groundnut__Healthy",
    # ── Red Gram ──────────────────────────────────────────────────────────────
    "Red_Gram___Wilt":                        "RedGram__Wilt",
    "Red_Gram___Anthracnose":                 "RedGram__Anthracnose",
    "Red_Gram___Leaf_Curl":                   "RedGram__Leaf_Curl",
    "Red_Gram___Healthy":                     "RedGram__Healthy",
    "Red_Gram___healthy":                     "RedGram__Healthy",
    # ── Chilli ────────────────────────────────────────────────────────────────
    "Chilli___Powdery_Mildew":                "Chilli__Powdery_Mildew",
    "Chilli___Tuta_Absoluta":                 "Chilli__Tuta_Absoluta",
    "Chilli___Anthracnose":                   "Chilli__Anthracnose",
    "Chilli___Healthy":                       "Chilli__Healthy",
    "Chilli___healthy":                       "Chilli__Healthy",
    # ── Maize ─────────────────────────────────────────────────────────────────
    "Maize___Northern_Leaf_Blight":           "Maize__Turcicum_Leaf_Blight",
    "Maize___Turcicum_Leaf_Blight":           "Maize__Turcicum_Leaf_Blight",
    "Maize___Downy_Mildew":                   "Maize__Downy_Mildew",
    "Maize___Common_Rust":                    "Maize__Rust",
    "Maize___Rust":                           "Maize__Rust",
    "Maize___Healthy":                        "Maize__Healthy",
    "Maize___healthy":                        "Maize__Healthy",
    # ── Generic PlantVillage "healthy" fallbacks ───────────────────────────────
    "Corn_(maize)___Northern_Leaf_Blight":    "Maize__Turcicum_Leaf_Blight",
    "Corn_(maize)___Common_rust_":            "Maize__Rust",
    "Corn_(maize)___healthy":                 "Maize__Healthy",
}


# ══════════════════════════════════════════════════════════════════════════════
# 1. IMAGE I/O & VALIDATION
# ══════════════════════════════════════════════════════════════════════════════

VALID_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".tiff", ".webp"}


def is_valid_image(path: Union[str, Path]) -> bool:
    """Return True if *path* points to a readable, non-corrupt image file."""
    path = Path(path)
    if path.suffix.lower() not in VALID_EXTENSIONS:
        return False
    try:
        with Image.open(path) as img:
            img.verify()        # Detects truncated / corrupt files
        return True
    except (UnidentifiedImageError, OSError):
        return False


def load_and_resize_pil(
    path: Union[str, Path],
    size: Tuple[int, int] = IMG_SIZE,
) -> np.ndarray:
    """
    Load a single image with PIL, convert to RGB, resize, and return as
    float32 numpy array in [0, 255] range.  Use preprocess_image() for
    MobileNetV2-normalised arrays.
    """
    with Image.open(path) as img:
        img = img.convert("RGB")
        img = img.resize(size, Image.LANCZOS)
    return np.array(img, dtype=np.float32)


# ══════════════════════════════════════════════════════════════════════════════
# 2. MOBILENETV2 PREPROCESSING
# ══════════════════════════════════════════════════════════════════════════════

def preprocess_image(
    image: Union[np.ndarray, tf.Tensor],
    target_size: Tuple[int, int] = IMG_SIZE,
) -> tf.Tensor:
    """
    Preprocess a single image tensor / numpy array for MobileNetV2 inference.

    Steps:
      1. Cast to float32
      2. Resize to *target_size* with bilinear interpolation
      3. Apply tf.keras.applications.mobilenet_v2.preprocess_input
         → scales pixels to [-1, 1]

    Args:
        image:       Raw image as numpy array (H×W×3) or tf.Tensor.
        target_size: (height, width) tuple.

    Returns:
        Preprocessed tf.Tensor with shape (height, width, 3).
    """
    image = tf.cast(image, tf.float32)
    image = tf.image.resize(image, target_size)
    image = tf.keras.applications.mobilenet_v2.preprocess_input(image)
    return image


def preprocess_image_from_path(
    path: Union[str, Path],
    target_size: Tuple[int, int] = IMG_SIZE,
) -> tf.Tensor:
    """
    Load a JPEG/PNG from *path* and return a preprocessed tensor ready for
    model inference (shape: 1 × H × W × 3, batch dimension included).
    """
    raw = tf.io.read_file(str(path))
    image = tf.image.decode_image(raw, channels=3, expand_animations=False)
    return tf.expand_dims(preprocess_image(image, target_size), axis=0)


# ══════════════════════════════════════════════════════════════════════════════
# 3. DATA AUGMENTATION
# ══════════════════════════════════════════════════════════════════════════════

def get_augmentation_layer() -> tf.keras.Sequential:
    """
    Return a Keras Sequential model that applies random augmentations.

    These layers are only active during training (training=True) and are
    a no-op during inference — no separate augmentation pipeline required.

    Augmentations applied:
      • Random horizontal flip
      • Random vertical flip
      • Random rotation up to ±10 %
      • Random zoom ±10 %
      • Random translation ±10 %
      • Random brightness & contrast adjustment
    """
    return tf.keras.Sequential(
        [
            tf.keras.layers.RandomFlip("horizontal_and_vertical"),
            tf.keras.layers.RandomRotation(0.10),         # ± 36°
            tf.keras.layers.RandomZoom(0.10),
            tf.keras.layers.RandomTranslation(0.10, 0.10),
            tf.keras.layers.RandomBrightness(0.15),
            tf.keras.layers.RandomContrast(0.15),
        ],
        name="data_augmentation",
    )


# ══════════════════════════════════════════════════════════════════════════════
# 4. DATASET BUILDING  (tf.data pipeline)
# ══════════════════════════════════════════════════════════════════════════════

def _collect_image_paths(
    data_dir: Union[str, Path],
    folder_map: Optional[Dict[str, str]] = None,
) -> Tuple[List[str], List[int]]:
    """
    Walk *data_dir* and collect (image_path, class_index) pairs.

    Each sub-directory of *data_dir* is treated as a class label.
    If *folder_map* is provided, sub-directory names are translated through
    it before looking up CLASS_INDEX.  Unknown directories are skipped with
    a warning.

    Returns:
        paths  – list of absolute file-path strings
        labels – parallel list of integer class indices
    """
    folder_map = folder_map or FOLDER_TO_CLASS
    data_dir = Path(data_dir)

    if not data_dir.exists():
        raise FileNotFoundError(f"Dataset directory not found: {data_dir}")

    paths, labels = [], []
    skipped_dirs, skipped_files = 0, 0

    for class_dir in sorted(data_dir.iterdir()):
        if not class_dir.is_dir():
            continue

        # Resolve directory name → canonical class label
        dir_name = class_dir.name
        canonical = folder_map.get(dir_name, dir_name)   # identity fallback

        if canonical not in CLASS_INDEX:
            logger.warning("Skipping unknown class directory: '%s'", dir_name)
            skipped_dirs += 1
            continue

        label_idx = CLASS_INDEX[canonical]

        for img_path in class_dir.iterdir():
            if img_path.suffix.lower() not in VALID_EXTENSIONS:
                skipped_files += 1
                continue
            paths.append(str(img_path))
            labels.append(label_idx)

    logger.info(
        "Collected %d images across %d classes  "
        "(skipped %d dirs, %d non-image files)",
        len(paths), len(set(labels)), skipped_dirs, skipped_files,
    )
    return paths, labels


def _make_tf_dataset(
    paths: List[str],
    labels: List[int],
    is_training: bool = True,
    batch_size: int = BATCH_SIZE,
    augment: bool = True,
    cache: bool = False,
) -> tf.data.Dataset:
    """
    Build an efficient tf.data.Dataset from file-path & label lists.

    Pipeline (training):
      file_path → decode → resize → MobileNetV2 preprocess → augment →
      batch → prefetch

    Pipeline (validation / test):
      file_path → decode → resize → MobileNetV2 preprocess →
      batch → prefetch
    """
    augmentation = get_augmentation_layer() if (is_training and augment) else None

    def load_image(path, label):
        raw = tf.io.read_file(path)
        img = tf.image.decode_image(raw, channels=3, expand_animations=False)
        img = preprocess_image(img)
        return img, label

    def apply_augmentation(img, label):
        img = augmentation(img, training=True)
        return img, label

    dataset = tf.data.Dataset.from_tensor_slices((paths, labels))

    if is_training:
        dataset = dataset.shuffle(buffer_size=len(paths), reshuffle_each_iteration=True)

    dataset = dataset.map(load_image, num_parallel_calls=AUTOTUNE)

    if cache:
        dataset = dataset.cache()           # Cache decoded images in RAM/disk

    if is_training and augmentation is not None:
        dataset = dataset.map(apply_augmentation, num_parallel_calls=AUTOTUNE)

    dataset = (
        dataset
        .batch(batch_size)
        .prefetch(AUTOTUNE)
    )
    return dataset


def build_dataset(
    data_dir: Union[str, Path],
    validation_split: float = 0.15,
    test_split: float = 0.10,
    batch_size: int = BATCH_SIZE,
    seed: int = 42,
    folder_map: Optional[Dict[str, str]] = None,
    cache: bool = False,
) -> Tuple[tf.data.Dataset, tf.data.Dataset, tf.data.Dataset]:
    """
    Build train / validation / test tf.data.Dataset objects from *data_dir*.

    Args:
        data_dir:          Root directory containing per-class sub-folders.
        validation_split:  Fraction of data for validation (default 0.15).
        test_split:        Fraction of data for final test (default 0.10).
        batch_size:        Mini-batch size (default 32).
        seed:              Random seed for reproducible splits.
        folder_map:        Optional override for directory-name → class mapping.
        cache:             Cache the decoded dataset in memory (speeds up
                           subsequent epochs on small datasets).

    Returns:
        (train_ds, val_ds, test_ds) — three prefetched tf.data.Dataset objects.
    """
    np.random.seed(seed)

    paths, labels = _collect_image_paths(data_dir, folder_map)
    paths = np.array(paths)
    labels = np.array(labels)

    # Shuffle once before splitting
    perm = np.random.permutation(len(paths))
    paths, labels = paths[perm], labels[perm]

    n = len(paths)
    n_test = int(n * test_split)
    n_val  = int(n * validation_split)
    n_train = n - n_val - n_test

    train_paths, train_labels = paths[:n_train],        labels[:n_train]
    val_paths,   val_labels   = paths[n_train:n_train+n_val], labels[n_train:n_train+n_val]
    test_paths,  test_labels  = paths[n_train+n_val:],  labels[n_train+n_val:]

    logger.info(
        "Split → train: %d | val: %d | test: %d",
        len(train_paths), len(val_paths), len(test_paths),
    )

    train_ds = _make_tf_dataset(train_paths, train_labels,
                                is_training=True, batch_size=batch_size,
                                augment=True, cache=cache)
    val_ds   = _make_tf_dataset(val_paths, val_labels,
                                is_training=False, batch_size=batch_size,
                                augment=False, cache=cache)
    test_ds  = _make_tf_dataset(test_paths, test_labels,
                                is_training=False, batch_size=batch_size,
                                augment=False, cache=cache)
    return train_ds, val_ds, test_ds


# ══════════════════════════════════════════════════════════════════════════════
# 5. EXPLORATORY UTILITIES
# ══════════════════════════════════════════════════════════════════════════════

def get_class_distribution(
    data_dir: Union[str, Path],
    folder_map: Optional[Dict[str, str]] = None,
) -> Dict[str, int]:
    """
    Count images per class in *data_dir* and return a {class_name: count} dict.
    """
    _, labels = _collect_image_paths(data_dir, folder_map)
    distribution: Dict[str, int] = {}
    for idx, name in enumerate(CLASS_NAMES):
        count = int(np.sum(np.array(labels) == idx))
        if count > 0:
            distribution[name] = count
    return distribution


def plot_class_distribution(
    data_dir: Union[str, Path],
    folder_map: Optional[Dict[str, str]] = None,
    figsize: Tuple[int, int] = (16, 6),
) -> None:
    """Plot a bar chart showing per-class image counts."""
    dist = get_class_distribution(data_dir, folder_map)
    names  = list(dist.keys())
    counts = list(dist.values())

    fig, ax = plt.subplots(figsize=figsize)
    colors = plt.cm.tab20(np.linspace(0, 1, len(names)))
    ax.bar(names, counts, color=colors, edgecolor="white", linewidth=0.6)
    ax.set_title("Class Distribution in Dataset", fontsize=14, fontweight="bold")
    ax.set_xlabel("Class")
    ax.set_ylabel("Number of Images")
    plt.xticks(rotation=45, ha="right", fontsize=8)
    plt.tight_layout()
    plt.show()


def visualize_batch(
    dataset: tf.data.Dataset,
    n_samples: int = 16,
    cols: int = 4,
) -> None:
    """
    Display a grid of sample images from a tf.data.Dataset.

    Images are de-normalised from MobileNetV2 scale ([-1, 1]) back to [0, 1]
    for display purposes only.
    """
    images, labels = next(iter(dataset))
    images = images.numpy()
    labels = labels.numpy()

    # Reverse MobileNetV2 preprocessing: [-1,1] → [0,1]
    images = (images + 1.0) / 2.0
    images = np.clip(images, 0.0, 1.0)

    n_samples = min(n_samples, len(images))
    rows = (n_samples + cols - 1) // cols

    fig = plt.figure(figsize=(cols * 3, rows * 3))
    gs  = gridspec.GridSpec(rows, cols, figure=fig)

    for i in range(n_samples):
        ax = fig.add_subplot(gs[i // cols, i % cols])
        ax.imshow(images[i])
        class_name = CLASS_NAMES[labels[i]] if labels[i] < len(CLASS_NAMES) else str(labels[i])
        ax.set_title(class_name.replace("__", "\n"), fontsize=7, pad=2)
        ax.axis("off")

    fig.suptitle("Sample Training Batch", fontsize=13, fontweight="bold")
    plt.tight_layout()
    plt.show()


def save_class_map(output_path: Union[str, Path] = "class_map.json") -> None:
    """
    Persist CLASS_NAMES and CLASS_INDEX as a JSON file.

    This file is later loaded by the inference script so it does not need
    to import data_preprocessing at runtime.
    """
    payload = {
        "class_names": CLASS_NAMES,
        "class_index": CLASS_INDEX,
        "num_classes": NUM_CLASSES,
    }
    with open(output_path, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)
    logger.info("Class map saved → %s", output_path)


# ══════════════════════════════════════════════════════════════════════════════
# QUICK SELF-TEST  (python data_preprocessing.py  <data_dir>)
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    import sys

    if len(sys.argv) < 2:
        print("Usage: python data_preprocessing.py <path_to_dataset_dir>")
        sys.exit(0)

    data_dir = sys.argv[1]
    logger.info("Running quick dataset sanity check on: %s", data_dir)

    dist = get_class_distribution(data_dir)
    print("\n── Class Distribution ──────────────────────────────────────────")
    for cls, cnt in sorted(dist.items()):
        print(f"  {cls:<40s} {cnt:>5d} images")
    print(f"\n  Total: {sum(dist.values())} images across {len(dist)} classes\n")

    train_ds, val_ds, test_ds = build_dataset(data_dir, batch_size=8)
    print("✔  train_ds:", train_ds)
    print("✔  val_ds  :", val_ds)
    print("✔  test_ds :", test_ds)
    save_class_map("class_map.json")
