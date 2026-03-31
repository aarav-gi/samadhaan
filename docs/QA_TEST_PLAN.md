# QA / Testing Plan

## Widget test plan
- App boot renders splash and routes to auth / onboarding / main shell correctly
- AI chat page restores saved session and draft
- Offline banner appears when connectivity switches offline
- Retry CTA appears for failed AI messages
- Backend settings page locks editing in prod flavor

## Integration test plan
- Sign in → onboarding → home
- AI Tutor send → loading → answer
- AI Tutor failure → retry → success
- AI Tutor cancel during loading → cancelled state preserved
- New chat + restore old chat from history
- Theme toggle persists across relaunch
- Profile preferences persist across relaunch

## Regression checklist
- No debug signing in release config
- No cleartext release network allowance
- Prod flavor does not allow runtime backend override
- AI auth header uses valid Firebase bearer token
- Chat history deletion updates active session safely

## Release readiness checklist
- Populate `android/key.properties`
- Provide flavor-specific `--dart-define` backend URL
- Run `flutter pub get`
- Run `flutter analyze`
- Run widget tests
- Run integration tests on Android device/emulator
- Build `dev`, `staging`, and `prod` flavors
- Validate Firebase config per flavor

## Test reporting format
- Build / commit id
- Flavor tested
- Device + Android version
- Passed scenarios
- Failed scenarios
- Screenshots/video links
- Severity + owner + re-test date
