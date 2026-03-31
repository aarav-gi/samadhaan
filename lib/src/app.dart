import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_environment.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/connectivity_service.dart';
import 'services/local_storage.dart';
import 'theme.dart';
import 'widgets/common.dart';

class SamadhaanApp extends StatefulWidget {
  final bool initialDarkMode;
  final String? startupError;
  final bool onboardingCompleted;

  const SamadhaanApp({
    super.key,
    required this.initialDarkMode,
    this.startupError,
    required this.onboardingCompleted,
  });

  @override
  State<SamadhaanApp> createState() => _SamadhaanAppState();
}

class _SamadhaanAppState extends State<SamadhaanApp> {
  late bool _isDarkMode;
  final _storage = LocalStorage();
  final _connectivity = ConnectivityService();

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _connectivity.startMonitoring();
  }

  @override
  void dispose() {
    _connectivity.stopMonitoring();
    super.dispose();
  }

  Future<void> _toggleTheme() async {
    setState(() => _isDarkMode = !_isDarkMode);
    await _storage.setDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppEnvironment.appName,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: widget.startupError != null
          ? _StartupErrorScreen(error: widget.startupError!)
          : StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _SplashScreen();
                }

                if (snapshot.data != null) {
                  // Logged in — check if onboarding done
                  return FutureBuilder<bool>(
                    future: _storage.isOnboardingDone(),
                    builder: (context, onbSnap) {
                      if (onbSnap.connectionState == ConnectionState.waiting) {
                        return const _SplashScreen();
                      }
                      final done = onbSnap.data ?? widget.onboardingCompleted;
                      if (!done) {
                        return OnboardingScreen(
                          onComplete: () async {
                            await _storage.setOnboardingDone();
                            if (context.mounted) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => MainShell(
                                    isDarkMode: _isDarkMode,
                                    onToggleTheme: _toggleTheme,
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      }
                      return MainShell(
                        isDarkMode: _isDarkMode,
                        onToggleTheme: _toggleTheme,
                      );
                    },
                  );
                }

                return const AuthScreen();
              },
            ),
    );
  }
}

// ─── Splash Screen ─────────────────────────────────────────────────────────────
class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.gradientHome,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeIn,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LogoBadge(),
                  const SizedBox(height: 24),
                  const Text(
                    'Samadhaan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your AI Study Partner',
                    style: TextStyle(
                      color: Colors.white.withSafeOpacity(0.8),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 56),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: Colors.white.withSafeOpacity(0.9),
                      strokeWidth: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Logo Badge ───────────────────────────────────────────────────────────────
class _LogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withSafeOpacity(0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withSafeOpacity(0.4), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withSafeOpacity(0.2),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.school_rounded, size: 52, color: Colors.white),
          Positioned(
            bottom: 14,
            right: 14,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.accentGreen,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Startup Error Screen ─────────────────────────────────────────────────────
class _StartupErrorScreen extends StatelessWidget {
  final String error;
  const _StartupErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0B1E), Color(0xFF16133A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.error.withSafeOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.error.withSafeOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: const Icon(Icons.error_outline_rounded,
                          size: 40, color: AppColors.error),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Startup Failed',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Firebase could not be initialized. Please check your google-services.json, package name, and Firebase project configuration.',
                      style: TextStyle(color: Colors.white60, fontSize: 15),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withSafeOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                            color: AppColors.error.withSafeOpacity(0.2)),
                      ),
                      child: SelectableText(
                        error,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}