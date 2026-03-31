import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBootstrapData {
  final bool initialDarkMode;
  final bool onboardingCompleted;
  final String? startupError;

  const AppBootstrapData({
    required this.initialDarkMode,
    required this.onboardingCompleted,
    this.startupError,
  });
}

class AppBootstrapper {
  const AppBootstrapper();

  Future<AppBootstrapData> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0x00000000),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    String? startupError;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      startupError = e.toString();
    }

    final prefs = await SharedPreferences.getInstance();
    return AppBootstrapData(
      initialDarkMode: prefs.getBool('isDarkMode') ?? false,
      onboardingCompleted: prefs.getBool('onboarding_done') ?? false,
      startupError: startupError,
    );
  }
}
