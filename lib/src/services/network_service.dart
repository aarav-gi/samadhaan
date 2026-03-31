import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

// ─── Exceptions ───────────────────────────────────────────────────────────────

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const NetworkException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

// ─── Network Service ──────────────────────────────────────────────────────────

class NetworkService {
  static const Duration _timeout = ApiConfig.defaultTimeout;
  static const int _maxRetries = ApiConfig.maxRetries;

  // ── GET ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    return _requestWithRetry(() async {
      final baseUrl = await ApiConfig.getBaseUrl();
      var uri = Uri.parse('$baseUrl$path');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }
      final response = await http
          .get(uri, headers: _buildHeaders(headers))
          .timeout(_timeout);
      return _decodeMap(response);
    });
  }

  // ── POST ──────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    return _requestWithRetry(() async {
      final baseUrl = await ApiConfig.getBaseUrl();
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: _buildHeaders(headers, includeContentType: true),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(_timeout);
      return _decodeMap(response);
    });
  }

  // ── PUT ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    return _requestWithRetry(() async {
      final baseUrl = await ApiConfig.getBaseUrl();
      final response = await http
          .put(
            Uri.parse('$baseUrl$path'),
            headers: _buildHeaders(headers, includeContentType: true),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(_timeout);
      return _decodeMap(response);
    });
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    return _requestWithRetry(() async {
      final baseUrl = await ApiConfig.getBaseUrl();
      final response = await http
          .delete(Uri.parse('$baseUrl$path'), headers: _buildHeaders(headers))
          .timeout(_timeout);
      return _decodeMap(response);
    });
  }

  // ── Ping ──────────────────────────────────────────────────────────────────
  Future<bool> pingBackend() async {
    try {
      final baseUrl = await ApiConfig.getBaseUrl();
      final response = await http
          .get(Uri.parse('$baseUrl${ApiConfig.health}'))
          .timeout(ApiConfig.shortTimeout);
      return response.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  // ── Internal ──────────────────────────────────────────────────────────────
  Map<String, String> _buildHeaders(
    Map<String, String>? extra, {
    bool includeContentType = false,
  }) {
    return {
      'Accept': 'application/json',
      if (includeContentType) 'Content-Type': 'application/json',
      ...?extra,
    };
  }

  Future<T> _requestWithRetry<T>(Future<T> Function() request) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await request();
      } catch (e) {
        if (attempts >= _maxRetries || !_isRetryable(e)) {
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 800 * attempts));
      }
    }
  }

  bool _isRetryable(Object e) {
    return e is SocketException || e is TimeoutException;
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    dynamic data;
    try {
      data = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } catch (_) {
      throw NetworkException(
        'Invalid server response (${response.statusCode}). Please try again.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      throw const AuthException('Session expired. Please login again.');
    }

    if (response.statusCode >= 400) {
      String message = 'Server error (${response.statusCode})';
      if (data is Map<String, dynamic>) {
        message = (data['message'] ?? data['error'] ?? message).toString();
      }
      throw NetworkException(message, statusCode: response.statusCode);
    }

    if (data is Map<String, dynamic>) return data;
    return <String, dynamic>{'data': data};
  }
}
