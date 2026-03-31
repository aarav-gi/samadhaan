# Samadhaan Flutter Source Package

This package contains an upgraded Flutter source project for the Samadhaan app.

## What was improved in this delivery
- Startup/bootstrap logic extracted out of `main.dart`
- Chat session repository boundary added for cleaner persistence usage
- Multi-agent execution sheet added for team-based continuation
- Existing release flavors, signing template, and hardening structure preserved

## Important limitation
This environment does not contain the Flutter SDK or Android build toolchain, so no APK/AAB was generated here.

## Build steps on your machine / Colab VM with Flutter
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --flavor dev --dart-define=SAMADHAAN_FLAVOR=dev
flutter build appbundle --flavor prod --dart-define=SAMADHAAN_FLAVOR=prod --dart-define=SAMADHAAN_BACKEND_URL=https://api.samadhaan.app
```

## Required before production
- Add real Firebase config
- Add real keystore via `android/key.properties`
- Validate API endpoints
- Run device QA
