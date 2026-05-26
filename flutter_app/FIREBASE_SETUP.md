# 🚀 Firebase Setup Guide

Since Firebase relies on secure credentials linked to your Google Account, you need to manually connect this Flutter app to your Firebase project. Follow these steps to get Authentication, Firestore, and Storage working.

## Step 1: Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** and name it (e.g., `agritech-crop-doctor`).
3. Disable Google Analytics (optional, for simplicity).
4. Click **Create project**.

## Step 2: Configure Android App
1. On the Project Overview page, click the **Android icon**.
2. **Android package name:** Enter `com.example.agritech_crop_doctor` (or whatever your `android/app/build.gradle` `applicationId` is).
3. **App nickname:** (Optional) "AgriTech Doctor"
4. **Debug signing certificate SHA-1:** (Required for Phone Auth).
   - In Android Studio, open the Gradle tab on the right, navigate to `Tasks -> android -> signingReport` and run it.
   - Or run `./gradlew signingReport` in the `android/` directory in terminal.
   - Copy the SHA-1 key and paste it in Firebase.
5. Click **Register app**.
6. **Download `google-services.json`** and place it in your Flutter project at `android/app/google-services.json`.
7. Click Next through the SDK steps (the Flutter app is already configured for FlutterFire).

## Step 3: Enable Authentication (Phone OTP)
1. In the Firebase console, go to **Build > Authentication**.
2. Click **Get Started**.
3. Go to the **Sign-in method** tab.
4. Click **Add new provider** -> **Phone**.
5. Toggle **Enable** and click **Save**.
6. **Testing Note:** Under the "Phone" provider settings, look for **Numbers for testing**. Add a dummy number (e.g., `+91 9999999999`) and a dummy OTP (e.g., `123456`). You *must* use this dummy number to test on an emulator without getting blocked by anti-spam.

## Step 4: Enable Cloud Firestore
1. Go to **Build > Firestore Database**.
2. Click **Create database**.
3. Choose **Start in test mode** (allows read/write for 30 days).
4. Select a location (e.g., `asia-south1` for India) and click **Enable**.
5. *(Optional but recommended)* Update the Security Rules later for production.

## Step 5: Enable Firebase Storage
1. Go to **Build > Storage**.
2. Click **Get Started**.
3. Choose **Start in test mode**.
4. Select the same location as Firestore and click **Done**.

## Step 6: Generate `firebase_options.dart` (Using FlutterFire CLI)
You need to generate the Dart initialization file.
1. Install Firebase CLI (if you haven't): `npm install -g firebase-tools`
2. Login to Firebase: `firebase login`
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
4. Run in your flutter project root:
   ```bash
   flutterfire configure
   ```
5. Select your project `agritech-crop-doctor` and the platforms you want (Android/iOS).
6. This will automatically generate `lib/firebase_options.dart`.

## Step 7: Run the App
Now that `google-services.json` and `firebase_options.dart` are in place, the app will successfully initialize Firebase on startup.
