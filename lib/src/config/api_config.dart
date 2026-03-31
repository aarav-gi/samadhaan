import 'package:shared_preferences/shared_preferences.dart';

import 'app_environment.dart';

/// Central API configuration with secure runtime override rules.
class ApiConfig {
  ApiConfig._();

  static const String _storageKey = 'samadhaan_api_base_url';
  static const Duration defaultTimeout = Duration(seconds: 20);
  static const Duration shortTimeout = Duration(seconds: 8);
  static const Duration uploadTimeout = Duration(seconds: 60);
  static const int maxRetries = 2;

  static const String apiPrefix = '/api';

  static const String authMe = '$apiPrefix/auth/me';
  static const String updateProfile = '$apiPrefix/auth/profile';
  static const String aiChat = '$apiPrefix/ai/chat';
  static const String materials = '$apiPrefix/materials';
  static const String groups = '$apiPrefix/groups';
  static const String testPapers = '$apiPrefix/tests';
  static const String mcq = '$apiPrefix/mcq';
  static const String health = '/health';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    if (AppEnvironment.allowRuntimeBackendOverride) {
      final saved = prefs.getString(_storageKey)?.trim();
      if (saved != null && saved.isNotEmpty) {
        return _normalizeUrl(saved);
      }
    }
    return AppEnvironment.defaultBackendUrl;
  }

  static Future<void> setBaseUrl(String value) async {
    if (!AppEnvironment.allowRuntimeBackendOverride) {
      throw ArgumentError(
        'Runtime backend override is disabled for production flavor.',
      );
    }

    final url = _normalizeUrl(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, url);
  }

  static Future<void> resetBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  static String _normalizeUrl(String value) {
    var url = value.trim();
    if (url.isEmpty) return AppEnvironment.defaultBackendUrl;

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = AppEnvironment.allowHttpLocalDevelopment ? 'http://$url' : 'https://$url';
    }

    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw ArgumentError('Please enter a valid backend URL.');
    }

    final isLocalHost = uri.host == '127.0.0.1' ||
        uri.host == '10.0.2.2' ||
        uri.host == 'localhost' ||
        uri.host.startsWith('192.168.') ||
        uri.host.startsWith('10.') ||
        uri.host.startsWith('172.16.');

    if (!AppEnvironment.allowHttpLocalDevelopment && uri.scheme != 'https') {
      throw ArgumentError('Production backend URL must use HTTPS.');
    }

    if (uri.scheme == 'http' && !isLocalHost) {
      throw ArgumentError('HTTP is allowed only for local development hosts.');
    }

    return url;
  }
}
