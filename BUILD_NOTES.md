# Build Notes

## Dev
flutter run --flavor dev --dart-define=SAMADHAAN_FLAVOR=dev

## Staging
flutter run --flavor staging --dart-define=SAMADHAAN_FLAVOR=staging --dart-define=SAMADHAAN_BACKEND_URL=https://staging-api.samadhaan.app

## Production
flutter build appbundle --flavor prod --dart-define=SAMADHAAN_FLAVOR=prod --dart-define=SAMADHAAN_BACKEND_URL=https://api.samadhaan.app

## Before production build
1. Copy `android/key.properties.example` to `android/key.properties`
2. Fill real keystore values
3. Confirm flavor-specific Firebase config if used
4. Run analyze + tests
