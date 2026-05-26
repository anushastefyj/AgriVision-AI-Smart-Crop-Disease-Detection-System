import requests
import json
import os

# Configuration
BASE_URL = os.environ.get("API_URL", "http://127.0.0.1:8000")
API_KEY = "agritech-dev-key-2024"
HEADERS = {"X-API-Key": API_KEY}

def test_health():
    print(f"Testing GET {BASE_URL}/health...")
    try:
        response = requests.get(f"{BASE_URL}/health", timeout=5)
        assert response.status_code == 200, f"Expected 200, got {response.status_code}"
        assert response.json()["status"] == "healthy"
        print("✓ Health check passed")
        return True
    except Exception as e:
        print(f"✗ Health check failed: {e}")
        return False

def test_crops():
    print(f"Testing GET {BASE_URL}/crops...")
    try:
        response = requests.get(f"{BASE_URL}/crops", headers=HEADERS, timeout=5)
        assert response.status_code == 200, f"Expected 200, got {response.status_code}"
        data = response.json()
        assert "total_crops" in data
        print(f"✓ Crops check passed ({data['total_crops']} crops found)")
        return True
    except Exception as e:
        print(f"✗ Crops check failed: {e}")
        return False

def test_predict_single(image_path="test_images/cotton_bollworm.jpg"):
    print(f"Testing POST {BASE_URL}/predict with {image_path}...")
    try:
        if not os.path.exists(image_path):
            print(f"  ! Warning: {image_path} not found. Skipping prediction test.")
            return True
            
        with open(image_path, "rb") as f:
            response = requests.post(
                f"{BASE_URL}/predict", 
                headers=HEADERS, 
                files={"file": (os.path.basename(image_path), f, "image/jpeg")},
                timeout=10
            )
        assert response.status_code == 200, f"Expected 200, got {response.status_code} - {response.text}"
        data = response.json()
        assert "disease" in data
        assert "confidence" in data
        print(f"✓ Single prediction passed: {data['disease']} ({data['confidence']*100:.1f}%)")
        return True
    except Exception as e:
        print(f"✗ Single prediction failed: {e}")
        return False

def test_predict_batch(image_paths=["test_images/cotton_bollworm.jpg"]):
    print(f"Testing POST {BASE_URL}/predict/batch...")
    try:
        files = []
        opened_files = []
        for path in image_paths:
            if os.path.exists(path):
                f = open(path, "rb")
                opened_files.append(f)
                files.append(("files", (os.path.basename(path), f, "image/jpeg")))
        
        if not files:
            print("  ! Warning: No test images found. Skipping batch prediction test.")
            return True

        response = requests.post(
            f"{BASE_URL}/predict/batch", 
            headers=HEADERS, 
            files=files,
            timeout=20
        )
        
        for f in opened_files:
            f.close()
            
        assert response.status_code == 200, f"Expected 200, got {response.status_code} - {response.text}"
        data = response.json()
        assert "successful" in data
        print(f"✓ Batch prediction passed: {data['successful']} successful predictions")
        return True
    except Exception as e:
        print(f"✗ Batch prediction failed: {e}")
        return False

if __name__ == "__main__":
    print(f"--- Running API Tests against {BASE_URL} ---")
    results = [
        test_health(),
        test_crops(),
        test_predict_single(),
        test_predict_batch()
    ]
    
    passed = sum(1 for r in results if r)
    total = len(results)
    
    print(f"\n--- Test Results: {passed}/{total} passed ---")
    if passed == total:
        print("ALL TESTS PASSED ✅")
        exit(0)
    else:
        print("SOME TESTS FAILED ❌")
        exit(1)
