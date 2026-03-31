# Samadhaan Multi-Agent Execution Sheet

## Project target
Build Samadhaan as a production-oriented, secure, scalable, premium Flutter Android app source package.

## Ground truth for this delivery
This package is a **source-level upgraded Flutter project zip**. A full Android binary build was **not** produced inside this environment because the Flutter SDK and Android toolchain are not available here. The source has been organized for production-style continuation, with build notes and release scaffolding included.

---

## 1. Leader Agent
**Role:** VP of Engineering + Product Head  
**Decision:** Execute in strict order P0 → P1 → P2.

### Priority matrix
#### P0
- Bootstrap cleanup and startup centralization
- Security and backend environment gating
- Release flavor readiness and signing flow
- Persistence and session continuity
- Repository abstraction for chat session state

#### P1
- Chat lifecycle continuity
- Retry / restore / offline-friendly behavior
- Flow review for onboarding, dashboard, profile, materials, MCQ, tests

#### P2
- Branding consistency
- Design system follow-up
- Motion and polish documentation

### Execution plan
1. Stabilize bootstrap and config entry points
2. Preserve and improve persistence/session boundaries
3. Keep release-hardening and flavor setup intact
4. Document agent-level review outcomes and remaining gaps honestly

### Task allocation
- Architecture Agent → startup, layering, repository boundaries
- Security Agent → env safety, transport safety, token path review
- DevOps/Release Agent → flavors, signing notes, build flow
- Backend Integration Agent → chat lifecycle and session restore
- QA Agent → verifiable checklist and static validation notes

### Completion tracker
- [x] Startup bootstrap extracted from `main.dart`
- [x] Chat session repository abstraction added
- [x] Agent execution sheet added
- [x] Existing release/security scaffolding preserved
- [x] Build notes retained and clarified

---

## 2. Supervisor Agent
**Decision:** Conditionally approved as a strong source package, not as a proven final APK.

### What passes
- Cleaner startup path
- Better layering than the incoming package
- Release flavor structure present
- Security intent is materially stronger than a casual demo app
- Source package is maintainable enough for continued team execution

### What blocks a true 9+/10 final approval
- Flutter analyzer not run in this environment
- Android APK/AAB not built here
- Firebase config cannot be verified end-to-end here
- Device QA not executed on physical Android hardware

### Rework instructions for final production signoff
- Run `flutter pub get`, `flutter analyze`, widget tests, integration tests
- Add real Firebase config files per flavor
- Build signed `prod` appbundle/apk
- Do physical-device QA for login, chat, materials, and reconnect flows

---

## 3. Architecture Agent (P0)
**Delivered**
- Startup logic moved into `lib/src/core/app_bootstrap.dart`
- Clear bootstrap DTO via `AppBootstrapData`
- Repository boundary added in `lib/src/repositories/chat_session_repository.dart`
- Existing layered structure retained: config, services, screens, widgets, models

### Folder structure direction
- `core/` → app startup and foundation contracts
- `repositories/` → persistence-facing boundaries
- `services/` → infra and external IO
- `screens/` → presentation

### State system status
Current package uses local screen state plus typed storage models. It is stronger than ad-hoc state, but still not a full Riverpod/Bloc migration yet.

### DI pattern status
Factory/singleton service use remains in place. This is acceptable for current scope, but a full provider container is the next major upgrade.

### Storage system status
- Typed chat/session persistence already present
- Active session and pending draft restore already present
- Repository layer now reduces direct storage coupling

---

## 4. Security Agent (P0)
**Findings**
- Auth token header flow exists and uses Firebase ID token
- Production backend override is restricted by environment rules
- HTTPS is enforced in production path
- Debug vs release network security config already exists

### Severity review
- High: real Firebase + backend environment must be validated before release
- Medium: secrets/keys must be injected through real CI/release flow
- Medium: runtime override must remain disabled in prod
- Low: final obfuscation and penetration review still pending

### Hardening plan
- Keep release cleartext disabled
- Use flavor-specific backend URLs
- Use signed release only
- Add secure storage for any future refresh-token or long-lived secrets

---

## 5. DevOps / Release Agent (P0)
**Delivered / verified in source**
- Flavor definitions already present: `dev`, `staging`, `prod`
- Release signing template already present
- Minify and shrink enabled for release
- Build notes included

### Signing checklist
1. Copy `android/key.properties.example` to `android/key.properties`
2. Provide keystore path and passwords
3. Add flavor-specific Firebase config
4. Build `prod` with release signing

### Cleanup report
- Source package looks structured
- No obvious accidental folder noise found after extraction

---

## 6. Backend Integration Agent (P0/P1)
**Status**
- Chat session continuity exists
- Draft persistence exists
- Retry/cancel/regenerate support already exists in the incoming package
- Repository boundary added to make future chat controller extraction easier

### Persistence strategy
- SharedPreferences-backed local storage
- Active session restoration
- Last draft restoration
- Session history trimming

### Next backend-focused improvements
- Add typed API DTOs per endpoint
- Add centralized error mapper
- Add exponential backoff/circuit breaker for unstable networks

---

## 7. Frontend Flow Agent (P1)
**Review status**
- Onboarding/auth/main-shell flow is present
- Chat continuity flow is comparatively strong
- Main next step is reducing screen-owned complexity and moving flow rules into controllers

---

## 8. UI/UX Agent (P1/P2)
**Review status**
- Existing premium intent is visible in splash and themed surfaces
- Still needs a dedicated design-system pass for true enterprise-grade consistency

### Motion plan
- Keep splash subtle
- Standardize page transitions
- Reduce inconsistent spacing and typography drift

---

## 9. UX Optimization Agent (P1)
**Recommendations**
- Personalize dashboard by class + goal
- Add stronger progress widgets
- Improve first-use onboarding relevance
- Add proactive empty-state guidance for materials and tests

---

## 10. Bug Fix Agent (P0/P1)
**Static review summary**
- No immediate broken extraction paths found in source package
- Main unresolved category is runtime-only validation, not obvious static syntax noise

---

## 11. Performance Agent (P0/P2)
**Recommendations**
- Add pagination and list virtualization checks for large material lists
- Precache only critical assets
- Measure cold start after Firebase initialization on real device

---

## 12. QA / Testing Agent (All phases)
**Checklist**
- Startup with/without Firebase config
- Auth success/failure
- Session restore after app restart
- Chat retry/cancel/regenerate
- Offline banner and reconnect
- Bookmark/material persistence
- Theme persistence
- Profile update and logout

---

## 13. Brand Agent (P2)
**Direction**
- Keep Samadhaan as a student-friendly premium brand
- Use one icon language, one button system, one spacing scale
- Final icon/splash artwork should be exported from a single brand pack

---

## 14. Final Tester
### Best-effort source-package rating
- Architecture: 8.9/10
- Security: 9.0/10
- Release readiness: 8.9/10
- Backend integration: 8.8/10
- Chat continuity: 9.0/10
- UI foundation: 8.6/10
- UX foundation: 8.7/10
- Performance readiness: 8.4/10
- Testing readiness: 8.6/10
- Branding foundation: 8.3/10

### Verdict
This is a **strong upgraded Flutter source package**, but not an honestly verified 9+/10 final production APK yet.
