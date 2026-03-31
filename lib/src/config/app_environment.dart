import 'dart:io';

/// Compile-time environment contract for Samadhaan.
///
/// Recommended usage:
/// flutter run --flavor dev --dart-define=SAMADHAAN_FLAVOR=dev
/// flutter build apk --flavor prod --dart-define=SAMADHAAN_FLAVOR=prod --dart-define=SAMADHAAN_BACKEND_URL=https://api.samadhaan.app
class AppEnvironment {
  AppEnvironment._();

  static const String flavor = String.fromEnvironment(
    'SAMADHAAN_FLAVOR',
    defaultValue: 'dev',
  );

  static const String _configuredBackendUrl = String.fromEnvironment(
    'SAMADHAAN_BACKEND_URL',
    defaultValue: '',
  );

  static bool get isDebugBuild {
    var isDebug = false;
    assert(() {
      isDebug = true;
      return true;
    }());
    return isDebug;
  }

  static bool get isProduction => flavor.toLowerCase() == 'prod';
  static bool get isStaging => flavor.toLowerCase() == 'staging';
  static bool get isDevelopment => !isProduction && !isStaging;

  static bool get allowRuntimeBackendOverride => !isProduction;
  static bool get allowDebugMenus => !isProduction;
  static bool get allowHttpLocalDevelopment => !isProduction;

  static String get appName {
    switch (flavor.toLowerCase()) {
      case 'prod':
        return 'Samadhaan';
      case 'staging':
        return 'Samadhaan Staging';
      default:
        return 'Samadhaan Dev';
    }
  }

  static String get defaultBackendUrl {
    final configured = _configuredBackendUrl.trim();
    if (configured.isNotEmpty) return _normalize(configured);

    if (allowHttpLocalDevelopment) {
      if (Platform.isAndroid) return 'http://10.0.2.2:8080';
      return 'http://127.0.0.1:8080';
    }

    return 'https://api.samadhaan.app';
  }

  static String _normalize(String value) {
    var url = value.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
