import 'src/app.dart';
import 'src/core/app_bootstrap.dart';

Future<void> main() async {
  const bootstrapper = AppBootstrapper();
  final bootstrap = await bootstrapper.initialize();

  runApp(
    SamadhaanApp(
      initialDarkMode: bootstrap.initialDarkMode,
      startupError: bootstrap.startupError,
      onboardingCompleted: bootstrap.onboardingCompleted,
    ),
  );
}
