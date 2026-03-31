# Architecture Plan

## Target structure
- `lib/src/config/` → compile-time env, API config
- `lib/src/services/` → backend, auth, persistence, connectivity
- `lib/src/screens/` → presentation surfaces
- `lib/src/widgets/` → reusable UI primitives
- `lib/src/models.dart` → typed domain models
- `test/` + `integration_test/` → verification

## State management approach (current best-effort)
- Local screen-owned state for presentation concerns
- Typed persistence models (`ChatSession`, `ChatMessage`) for continuity
- Singleton service layer for auth/network/storage/connectivity

## Recommended next step
Move complex screens (AI chat, profile, materials) to dedicated `ChangeNotifier` or Riverpod controllers so UI widgets become thin and testable.

## DI / service pattern
- `AppEnvironment` for compile-time configuration
- `ApiConfig` for runtime-safe backend resolution
- Singleton services used as app-wide entry points

## Session restore design
- Save active chat session id
- Save pending draft
- Save up to 20 typed chat sessions
- Restore latest/active session on next launch
- Preserve retry/regenerate continuity using latest user prompt
