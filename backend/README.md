# 🌿 AgriTech Crop Disease Detection — Phase 2: FastAPI Backend

A production-ready REST API that serves the Phase 1 MobileNetV2 crop disease detection model.
Built with **FastAPI + Uvicorn**, deployable on **Render.com** (free tier).

---

## 📁 Project Structure

```
backend/
├── main.py                        ← FastAPI app entry point
├── config.py                      ← Settings & environment variables
├── requirements.txt               ← Python dependencies
├── Dockerfile                     ← Container build
├── render.yaml                    ← Render.com deployment config
├── .env.example                   ← Environment variable template
├── model/
│   ├── crop_disease_model_quantized.tflite  ← Place trained model here
│   ├── crop_disease_model.h5                ← Fallback Keras model
│   ├── class_labels.json          ← Disease metadata (included)
│   └── telugu_translations.json   ← Telugu translations (included)
├── schemas/
│   └── prediction.py              ← Pydantic request/response models
├── utils/
│   ├── preprocessing.py           ← Image → MobileNetV2 tensor
│   └── predictions.py             ← ModelManager singleton
├── routers/
│   ├── health.py                  ← GET /health
│   ├── crops.py                   ← GET /crops
│   └── predict.py                 ← POST /predict, POST /predict/batch
└── postman/
    └── agritech_api.json          ← Postman collection for testing
```

---

## 🚀 Quick Start (Local Development)

### 1. Install dependencies

```bash
cd agritech_ai_project/backend
pip install -r requirements.txt
```

### 2. Configure environment

```bash
cp .env.example .env
# Edit .env if needed (default values work out of the box)
```

### 3. Add your trained model (optional)

Copy the model files from Phase 1 Colab output:
```bash
# Place these files in backend/model/
crop_disease_model_quantized.tflite   ← preferred (smaller, faster)
crop_disease_model.h5                 ← fallback
```

> ⚠️ **No model yet?** The server runs in **DEMO MODE** automatically.
> All endpoints work and return realistic mock predictions.

### 4. Start the server

```bash
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Server is now running at:
- **API**: http://localhost:8000
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

---

## 🔌 API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/` | ❌ | Welcome message |
| GET | `/health` | ❌ | Server & model status |
| GET | `/crops` | ✅ | All supported crops & diseases |
| POST | `/predict` | ✅ | Single image prediction |
| POST | `/predict/batch` | ✅ | Batch of up to 10 images |
| GET | `/docs` | ❌ | Interactive Swagger UI |

**Auth:** Include `X-API-Key: agritech-dev-key-2024` header on all ✅ endpoints.

---

## 🧪 Testing with curl

### Health check (no auth)
```bash
curl http://localhost:8000/health
```

### Get supported crops
```bash
curl -H "X-API-Key: agritech-dev-key-2024" \
     http://localhost:8000/crops
```

### Single image prediction
```bash
curl -X POST http://localhost:8000/predict \
     -H "X-API-Key: agritech-dev-key-2024" \
     -F "file=@/path/to/leaf_image.jpg"
```

### Batch prediction (2 images)
```bash
curl -X POST http://localhost:8000/predict/batch \
     -H "X-API-Key: agritech-dev-key-2024" \
     -F "files=@cotton_leaf.jpg" \
     -F "files=@maize_leaf.jpg"
```

### Example successful response (POST /predict)
```json
{
  "disease": "Cotton Bollworm",
  "crop": "Cotton",
  "confidence": 0.924,
  "severity": "High",
  "is_healthy": false,
  "symptoms": "Bored entry holes in squares and bolls, shedding of unopened flower buds...",
  "treatment": "Apply Chlorpyrifos 20EC at 2ml/litre of water...",
  "prevention": "Deploy pheromone traps at 5 per acre. Plant Bt-cotton varieties...",
  "organic_remedy": "Spray Neem Seed Kernel Extract (NSKE) 5%...",
  "telugu": {
    "disease_name": "పత్తి బొంగురు పురుగు",
    "crop_name": "పత్తి",
    "severity": "అధికం",
    "treatment": "క్లోర్పిరిఫాస్ 20EC 2ml/లీటరు నీటికి కలిపి చల్లాలి...",
    "prevention": "పంట మార్పిడి చేయండి...",
    "organic_remedy": "NSKE 5% చల్లండి..."
  },
  "top_predictions": [
    {"rank": 1, "class_key": "Cotton__Bollworm", "disease": "Cotton Bollworm", "confidence": 0.924},
    {"rank": 2, "class_key": "Cotton__Aphids",   "disease": "Cotton Aphids",   "confidence": 0.051},
    {"rank": 3, "class_key": "Maize__Rust",       "disease": "Maize Common Rust", "confidence": 0.012}
  ],
  "inference_time_ms": 45.2,
  "model_version": "1.0",
  "demo_mode": false
}
```

---

## 🐳 Docker

```bash
# Build image
docker build -t agritech-api .

# Run with .env file
docker run -p 8000:8000 --env-file .env agritech-api

# Run with individual env vars
docker run -p 8000:8000 \
  -e API_KEY=your-secure-key \
  -e MODEL_VERSION=1.0 \
  agritech-api
```

---

## ☁️ Deploy to Render.com (Free Tier)

1. Push code to a **GitHub repository**
2. Go to [dashboard.render.com](https://dashboard.render.com) → **New** → **Web Service**
3. Connect your GitHub repo
4. Render auto-detects `render.yaml` — just click **Deploy**
5. After deploy, find your auto-generated `API_KEY` in the Environment tab

> 💡 **Free tier note:** The service sleeps after 15 minutes of inactivity.
> The first request after sleep takes ~30s (cold start). Use a cron service
> (e.g., UptimeRobot) to ping `/health` every 10 minutes to stay warm.

**Your API URL:** `https://agritech-crop-disease-api.onrender.com`

---

## 🌾 Supported Crops & Classes

| Crop | Disease Classes | Healthy |
|------|----------------|---------|
| Cotton | Bollworm, Aphids, Yellow Vein Mosaic | ✅ |
| Groundnut | Tikka Disease, Rust, Leaf Spot | ✅ |
| Red Gram | Wilt, Anthracnose, Leaf Curl | ✅ |
| Chilli | Powdery Mildew, Tuta Absoluta, Anthracnose | ✅ |
| Maize | Turcicum Leaf Blight, Downy Mildew, Rust | ✅ |

**Total: 20 classes** (15 disease + 5 healthy)

---

## ⚙️ Configuration

All settings are controlled via environment variables (`.env` file or system env):

| Variable | Default | Description |
|----------|---------|-------------|
| `API_KEY` | `agritech-dev-key-2024` | Authentication key |
| `MODEL_TFLITE_PATH` | `model/crop_disease_model_quantized.tflite` | TFLite model path |
| `MODEL_H5_PATH` | `model/crop_disease_model.h5` | Keras model path |
| `MAX_IMAGE_SIZE_MB` | `5` | Maximum upload size |
| `MAX_BATCH_SIZE` | `10` | Max images per batch request |
| `TOP_K_PREDICTIONS` | `3` | Number of ranked predictions |
| `CORS_ORIGINS` | `*` | Allowed origins (restrict in prod) |
| `LOG_LEVEL` | `INFO` | Logging verbosity |

---

## 🔒 Security Notes

- Change `API_KEY` before production deployment — use `python -c "import secrets; print(secrets.token_hex(32))"`
- Restrict `CORS_ORIGINS` to your Flutter app domain in production
- The model files are **not included** in the repo — add them after Phase 1 training
- Add `.env` to `.gitignore` — never commit secrets

---

## 🧪 Testing with Postman

1. Open Postman → **Import** → select `postman/agritech_api.json`
2. Set collection variables: `base_url` and `api_key`
3. Run requests in this order:
   - `GET /health` (verify server is up)
   - `GET /crops` (verify model metadata loaded)
   - `POST /predict` (upload a leaf image)

---

## 📱 Phase 3 Preview (Flutter Integration)

The API is designed for Flutter mobile app integration:

```dart
// Flutter HTTP call example
final request = http.MultipartRequest(
  'POST',
  Uri.parse('https://your-api.onrender.com/predict'),
)
  ..headers['X-API-Key'] = 'your-api-key'
  ..files.add(await http.MultipartFile.fromPath('file', imagePath));

final response = await request.send();
final result = jsonDecode(await response.stream.bytesToString());
print(result['disease']);       // "Cotton Bollworm"
print(result['telugu']['disease_name']);  // "పత్తి బొంగురు పురుగు"
```
