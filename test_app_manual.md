# Manual Testing Checklist for Crop Disease Doctor App

## 1. Backend (FastAPI) Verification
- [ ] `POST /predict` returns correct JSON with disease, confidence, and Telugu fields.
- [ ] `POST /predict/batch` successfully processes multiple images and returns an array.
- [ ] `GET /health` returns `{"status": "healthy"}`.
- [ ] `GET /crops` returns the list of 5 supported crops and 25 diseases.
- [ ] **Error Handling**: Missing API key returns 401 Unauthorized.
- [ ] **Error Handling**: Invalid image file returns 400 Bad Request.

## 2. Flutter App - Core UI
- [ ] **Home Screen**: All crop icons render correctly; language toggle switches between English and Telugu immediately.
- [ ] **Camera Screen**: Camera opens successfully, captures image, and displays preview.
- [ ] **Gallery Screen**: Image picker opens successfully, selects image, and displays preview.
- [ ] **History Screen**: Displays past diagnoses; swipe-to-delete removes the entry.
- [ ] **Settings Screen**: Language toggle and voice speed dropdown work as expected.

## 3. Flutter App - Functional Tests
- [ ] **Auth**: Sign up/login with phone OTP works (use test number if in emulator).
- [ ] **Prediction Flow**: Capture image -> Upload -> Get prediction in < 5 seconds.
- [ ] **TTS**: Tap "Listen" on the result screen; Telugu voice output plays correctly.
- [ ] **Share**: Tap "Share" on the result screen; WhatsApp sharing populates with formatted Telugu/English text.
- [ ] **Database**: Diagnosis is saved to Firestore after a successful prediction.

## 4. Edge Cases & Resilience
- [ ] **Offline Mode**: Turn off internet -> Make prediction (should fail gracefully) OR view History (should load from local cache).
- [ ] **Offline Sync**: Save a result while offline, reconnect internet, verify it syncs to Firestore.
- [ ] **UI Responsiveness**: Test on a small screen (5-inch) to ensure no overflow errors on Result Screen.
- [ ] **Stress Test**: Complete 10 prediction cycles without the app crashing (verifies memory management with image picker).
