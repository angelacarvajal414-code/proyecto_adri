import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_routes.dart';
import 'session_service.dart';

export 'api_routes.dart';

/// Cliente HTTP Express + Supabase.
class ApiService {
  static const String _remoteUrl = 'https://rincon-de-adri.onrender.com';
  static const String _localUrl = 'http://localhost:3000';
  static const Duration _requestTimeout = Duration(seconds: 60);

  /// Render free tier puede tardar >60s al despertar.
  static const Duration loginTimeout = Duration(seconds: 120);

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String? overrideBaseUrl;

  static String get baseUrl {
    if (overrideBaseUrl != null && overrideBaseUrl!.trim().isNotEmpty) {
      return overrideBaseUrl!.trim().replaceFirst(RegExp(r'/$'), '');
    }
    if (_configuredBaseUrl.trim().isNotEmpty) {
      return _configuredBaseUrl.trim().replaceFirst(RegExp(r'/$'), '');
    }
    if (kIsWeb) return _remoteUrl;
    if (defaultTargetPlatform == TargetPlatform.android) return _remoteUrl;
    if (kReleaseMode) return _remoteUrl;
    return _localUrl;
  }

  static String? get _token => SessionService.instancia.token;

  static Map<String, String> _headers({String? token, bool json = true}) {
    final t = token ?? _token;
    return {
      if (json) 'Content-Type': 'application/json',
      if (t != null && t.isNotEmpty) 'Authorization': 'Bearer $t',
    };
  }

  static Future<Map<String, dynamic>> get(
    String path, {
    String? token,
    Map<String, String>? query,
    Duration timeout = _requestTimeout,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final response =
        await http.get(uri, headers: _headers(token: token)).timeout(timeout);
    return _decode(response);
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
    Duration timeout = _requestTimeout,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(timeout);
    return _decode(response);
  }

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl$path'),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> delete(
    String path, {
    String? token,
  }) async {
    final response = await http
        .delete(Uri.parse('$baseUrl$path'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  static Future<void> wakeUp({
    Duration timeout = const Duration(seconds: 90),
  }) async {
    try {
      await http.get(Uri.parse('$baseUrl/')).timeout(timeout);
    } catch (_) {}
  }

  static Future<bool> ping() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/'))
          .timeout(const Duration(seconds: 8));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      decoded = {
        'error': 'Respuesta inválida del servidor (${response.statusCode})',
      };
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = decoded['error']?.toString() ??
          decoded['message']?.toString() ??
          decoded['mensaje']?.toString() ??
          'Error del servidor (${response.statusCode})';
      throw ApiException(msg, statusCode: response.statusCode);
    }
    return decoded;
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}
