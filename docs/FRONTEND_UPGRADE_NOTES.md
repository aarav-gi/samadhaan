# Samadhaan frontend upgrade notes

This package is an upgraded source bundle based on the provided `samadhaan_app_source_upgraded_v2.3.zip`.

## Added in this upgrade
- Notification center page
- Direct chat inbox page
- Direct chat thread page
- Progress dashboard page
- Permission hub page
- Local persistence models for:
  - notifications
  - direct chats
  - progress snapshot
  - app-side permission states
- Home page shortcuts to:
  - inbox
  - notifications
  - progress dashboard
- Profile page productivity hub and permission hub entry

## Important note
This is a stronger frontend source package, but it is **not a verified full implementation of every feature listed in the multi-agent execution sheet**.
Flutter SDK was not available in the environment, so this bundle was prepared as a source-level upgrade and repackaged without running a local Flutter build.
