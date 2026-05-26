# 🌿 AgriTech AI — Phase 1: Crop Disease Detection Model

## Project Structure

```
agritech_ai_project/
├── crop_disease_training.ipynb   ← Google Colab notebook (MAIN)
├── data_preprocessing.py         ← Dataset loading & tf.data pipeline
├── model_inference.py            ← Inference script (local testing)
├── requirements.txt              ← Python dependencies
└── COLAB_INSTRUCTIONS.md         ← This file
```

---

## 🚀 Running in Google Colab — Step-by-Step

### Step 1: Upload the Notebook

1. Go to **[colab.research.google.com](https://colab.research.google.com)**
2. Click **File → Upload notebook**
3. Select `crop_disease_training.ipynb`

### Step 2: Enable GPU Runtime

> ⚡ **CRITICAL** — Without GPU, training will take hours instead of minutes.

1. Click **Runtime** → **Change runtime type**
2. Under Hardware accelerator, select **T4 GPU**
3. Click **Save**

### Step 3: Get Kaggle API Key

1. Go to **[kaggle.com](https://www.kaggle.com)** → Click your profile icon → **Settings**
2. Scroll to **API** section → Click **"Create New API Token"**
3. This downloads `kaggle.json` to your computer
4. Keep this file ready — you'll upload it in Section 2 of the notebook

### Step 4: Run the Notebook

Execute cells in order (**Section 1 → Section 13**):

| Section | What it does | Est. Time |
|---------|-------------|-----------|
| Section 1 | Setup & imports | ~1 min |
| Section 2 | Kaggle download (50K+ images) | ~5-10 min |
| Section 3 | Dataset mapping & class setup | ~1 min |
| Section 4 | Build tf.data pipeline + augmentation | ~1 min |
| Section 5 | Define MobileNetV2 model | < 1 min |
| Section 6 | **Phase 1 Training** (frozen backbone) | ~10-20 min |
| Section 7 | **Phase 2 Fine-tuning** (top layers) | ~15-30 min |
| Section 8 | Evaluation, confusion matrix | ~5 min |
| Section 9 | Save .h5 and SavedModel | ~1 min |
| Section 10 | **TFLite conversion** (mobile) | ~3 min |
| Section 11 | Sample prediction visualisation | ~1 min |
| Section 12 | **Download all artifacts** | ~2 min |

**Total estimated time: ~45-75 minutes**

---

## 🏗️ Model Architecture

```
Input: 224 × 224 × 3  (RGB leaf image)
    │
    ▼
MobileNetV2 Backbone (pretrained on ImageNet)
  Phase 1: ALL layers frozen
  Phase 2: Top 55 layers unfrozen for fine-tuning
    │
    ▼
GlobalAveragePooling2D  →  (1280,)
    │
    ▼
BatchNormalization
    │
    ▼
Dense(128, ReLU)
    │
    ▼
Dropout(0.5)
    │
    ▼
Dense(20, Softmax)  →  20 class probabilities
```

### Why MobileNetV2?
- **Lightweight**: ~14MB, fits in a mobile app
- **Fast**: Depthwise separable convolutions, optimised for edge devices
- **Accurate**: Strong ImageNet feature representations transfer well to plant diseases
- **TFLite ready**: First-class Android/iOS support

---

## 🌱 Target Classes (20 Total)

| Crop | Disease Classes | Healthy |
|------|----------------|---------|
| Cotton | Bollworm, Aphids, Yellow Vein Mosaic | ✅ |
| Groundnut | Tikka Disease, Rust, Leaf Spot | ✅ |
| Red Gram | Wilt, Anthracnose, Leaf Curl | ✅ |
| Chilli | Powdery Mildew, Tuta Absoluta, Anthracnose | ✅ |
| Maize | Turcicum Leaf Blight, Downy Mildew, Rust | ✅ |

---

## 📁 Output Files (Downloaded as ZIP)

After running the notebook, you'll download a ZIP containing:

```
crop_disease_phase1_outputs.zip
├── Models/
│   ├── crop_disease_model.h5                 ← Full Keras model
│   ├── crop_disease_model.tflite             ← TFLite (float32)
│   ├── crop_disease_model_quantized.tflite   ← TFLite (int8, ~3-5x smaller)
│   └── class_map.json                        ← Class name mapping
├── Plots/
│   ├── training_curves.png                   ← Loss & accuracy history
│   ├── confusion_matrix.png                  ← Per-class confusion matrix
│   ├── per_class_accuracy.png                ← Bar chart by class
│   ├── sample_batch.png                      ← Augmented training samples
│   └── sample_predictions.png               ← True vs predicted labels
└── Logs/
    ├── full_training_log.csv                 ← Epoch-by-epoch metrics
    └── classification_report.txt            ← Precision/recall/F1
```

---

## 🧪 Testing Inference Locally

After downloading the model, test it with the inference script:

```bash
# Install dependencies
pip install tensorflow Pillow matplotlib

# Single image prediction
python model_inference.py --model crop_disease_model.h5 --image leaf.jpg --top_k 3

# Batch folder prediction
python model_inference.py --model crop_disease_model.h5 --folder ./test_images/ --csv results.csv

# TFLite model (faster on mobile/edge)
python model_inference.py --model crop_disease_model_quantized.tflite --image leaf.jpg
```

### Example Output
```
═════════════════════════════════════════════════════════════════
  CROP DISEASE DETECTION RESULTS
═════════════════════════════════════════════════════════════════

  📷  leaf_image.jpg
  ────────────────────────────────────────────────────────────
  #1  Maize__Turcicum_Leaf_Blight           94.2 %  ████████████████████
       💡 Plant resistant hybrids; apply propiconazole fungicide.
       ⏱  Inference time: 23.4 ms
  #2  Maize__Downy_Mildew                    4.1 %  █░░░░░░░░░░░░░░░░░░░
  #3  Maize__Healthy                         1.2 %  ░░░░░░░░░░░░░░░░░░░░
```

---

## ⚙️ Preprocessing Utilities (data_preprocessing.py)

Use this module for custom dataset preparation:

```python
from data_preprocessing import build_dataset, CLASS_NAMES, save_class_map

# Build tf.data pipelines
train_ds, val_ds, test_ds = build_dataset(
    data_dir='path/to/your/dataset',
    validation_split=0.15,
    test_split=0.10,
    batch_size=32,
)

# Inspect class distribution
from data_preprocessing import plot_class_distribution
plot_class_distribution('path/to/your/dataset')

# Save class map for inference script
save_class_map('class_map.json')
```

---

## 🎯 Success Criteria Checklist

- [ ] Model achieves ≥ 85% accuracy on validation set
- [ ] All 20 classes are represented in the dataset
- [ ] Colab notebook runs without errors end-to-end
- [ ] `.h5` model saves successfully
- [ ] Quantized `.tflite` model < 15 MB
- [ ] `model_inference.py` produces correct predictions
- [ ] Confusion matrix generated for all classes
- [ ] Classification report (precision/recall/F1) saved

---

## 🔧 Troubleshooting

### Out of Memory (OOM) Errors
- Reduce `BATCH_SIZE` from 32 → 16 in Section 4
- Reduce `MAX_IMAGES_PER_CLASS` from 2000 → 1000 in Section 3

### Dataset Classes Not Found
- Check the `FOLDER_TO_CLASS` mapping in Section 3.2
- The Kaggle `emmarex/plantdisease` dataset may use slightly different folder names
- Print `available_dirs` to see exact folder names in your download

### Accuracy Below 85%
1. Ensure GPU is enabled (Runtime → Change runtime type → T4)
2. Increase `PHASE1_EPOCHS` from 30 → 50
3. Reduce `FINE_TUNE_FROM` from 100 → 80 (unfreeze more layers)
4. Add more training images (remove the `MAX_IMAGES_PER_CLASS` cap)

### Kaggle API Errors
```
401 Unauthorized: Make sure your kaggle.json has a valid username and key
```
→ Re-create your API token at kaggle.com → Settings → API → Create New API Token

---

## 📱 Phase 2 Preview (Mobile App)

The `.tflite` model from Phase 1 will be integrated into:
- **Android app** using TensorFlow Lite Android library
- **iOS app** using Core ML / TFLite iOS
- **Web app** using TensorFlow.js

The `class_map.json` provides the class-name mapping needed by the app.

---

## 📜 License & Dataset Attribution

- **PlantVillage Dataset**: Hughes, D.P. & Salathé, M. (2015). An open access repository of images on plant health. arXiv:1511.08060
- **MobileNetV2**: Sandler et al. (2018). MobileNetV2: Inverted Residuals and Linear Bottlenecks. CVPR 2018.
