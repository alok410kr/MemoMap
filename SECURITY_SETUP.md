# Security Setup Guide

##  IMPORTANT: Firebase Credentials

This repository does NOT include Firebase configuration files for security reasons. You need to set up your own Firebase project.

## Files You Need to Create

The following files are gitignored and must be created locally:

1. `lib/firebase_options.dart`
2. `android/app/google-services.json`
3. `ios/Runner/GoogleService-Info.plist`
4. `firebase.json`
5. `ios/firebase_app_id_file.json`

## API Keys to Configure

You also need to add Google Maps API keys in:

1. `android/app/src/main/AndroidManifest.xml` - Uncomment and add your Android Maps API key
2. `ios/Runner/AppDelegate.swift` - Uncomment and add your iOS Maps API key

## Setup Instructions

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use an existing one
3. Enable the following services:
   - Authentication (Google Sign-In)
   - Cloud Firestore
   - Cloud Storage

### 2. Add Android App

1. In Firebase Console, click "Add app" → Android
2. Package name: `com.etackel.memomap`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### 3. Add iOS App

1. In Firebase Console, click "Add app" → iOS
2. Bundle ID: `com.etackel.memomap`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`

### 4. Generate Firebase Options

Run the FlutterFire CLI to generate `firebase_options.dart`:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

This will automatically create:
- `lib/firebase_options.dart`
- `firebase.json`
- `ios/firebase_app_id_file.json`

### 5. Get Google Maps API Keys

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to "APIs & Services" → "Credentials"
4. Create API keys for:
   - Android (with package name restriction: `com.etackel.memomap`)
   - iOS (with bundle ID restriction: `com.etackel.memomap`)
5. Enable "Maps SDK for Android" and "Maps SDK for iOS"

### 6. Add Google Maps API Keys

**For Android:**
Edit `android/app/src/main/AndroidManifest.xml` and uncomment:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ANDROID_MAPS_API_KEY"/>
```

**For iOS:**
Edit `ios/Runner/AppDelegate.swift` and uncomment:
```swift
GMSServices.provideAPIKey("YOUR_IOS_MAPS_API_KEY")
```

### 7. Configure Firebase Authentication

1. In Firebase Console → Authentication → Sign-in method
2. Enable "Google" sign-in provider
3. Add your SHA-1 certificate fingerprint for Android:

```bash
cd android
./gradlew signingReport
```

Copy the SHA-1 from the debug keystore and add it to Firebase Console.

## Template Files

A template file `lib/firebase_options.dart.example` is provided as a reference.

## Security Notes

- **NEVER** commit these files to version control
- **NEVER** share your API keys publicly
- If credentials are exposed, regenerate them immediately in Firebase Console
- Consider using environment-specific configurations for production

## Exposed Credentials?

If you accidentally committed credentials:

1. **Immediately** regenerate all API keys in Firebase Console
2. Remove files from Git history using BFG Repo-Cleaner or git filter-branch
3. Force push the cleaned history
4. Rotate all affected credentials

## Need Help?

Refer to the [FlutterFire documentation](https://firebase.flutter.dev/docs/overview) for detailed setup instructions.
