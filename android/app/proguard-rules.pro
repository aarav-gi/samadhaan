# Samadhaan release hardening rules.
-dontwarn kotlin.Unit
-dontwarn org.conscrypt.**
-keep class io.flutter.app.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
