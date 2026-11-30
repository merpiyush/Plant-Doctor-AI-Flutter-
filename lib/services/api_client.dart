import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

/// Thrown for any failed API call. [message] is safe to show to the user.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Small HTTP helper: attaches the login token, parses JSON, maps errors.
/// Only the login token is stored on the device — all real data is in MySQL.
class ApiClient {
  static const _keyToken = 'auth_token_v2';
  static const _timeout = Duration(seconds: 25);

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
  }

  static Future<Map<String, String>> _headers({bool json = true}) async {
    final token = await getToken();
    return {
      if (json) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> get(String path) =>
      _send(() async => http.get(Uri.parse('${ApiConfig.api}$path'), headers: await _headers()));

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      _send(() async => http.post(Uri.parse('${ApiConfig.api}$path'),
          headers: await _headers(), body: jsonEncode(body)));

  static Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) =>
      _send(() async => http.put(Uri.parse('${ApiConfig.api}$path'),
          headers: await _headers(), body: jsonEncode(body)));

  /// Multipart upload (used to store the scanned plant photo + AI result).
  static Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required List<int> fileBytes,
    required String fileName,
  }) {
    return _send(() async {
      final req = http.MultipartRequest('POST', Uri.parse('${ApiConfig.api}$path'));
      req.headers.addAll(await _headers(json: false));
      req.fields.addAll(fields);
      req.files.add(http.MultipartFile.fromBytes(fileField, fileBytes, filename: fileName));
      final streamed = await req.send();
      return http.Response.fromStream(streamed);
    });
  }

  static Future<List<int>?> downloadBytes(String url) async {
    try {
      final res = await http.get(Uri.parse(url)).timeout(_timeout);
      return res.statusCode == 200 ? res.bodyBytes : null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> _send(Future<http.Response> Function() call) async {
    // Retries only when the server could not be reached (e.g. backend still
    // starting). Errors returned BY the server (wrong password etc.) are not retried.
    for (var attempt = 1; ; attempt++) {
      try {
        final res = await call().timeout(_timeout);
        Map<String, dynamic> data = {};
        if (res.body.isNotEmpty) {
          try {
            data = jsonDecode(res.body) as Map<String, dynamic>;
          } catch (_) {}
        }
        if (res.statusCode >= 200 && res.statusCode < 300) return data;

        if (res.statusCode == 401 && (await getToken()) != null) {
          // Token expired/invalid -> force a fresh login next time
          await clearToken();
        }
        throw ApiException(
          (data['error'] as String?) ?? 'Server error (${res.statusCode}).',
          res.statusCode,
        );
      } on ApiException {
        rethrow;
      } on TimeoutException {
        throw const ApiException('The server took too long to respond. Please try again.');
      } catch (_) {
        if (attempt < 3) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        throw ApiException(
          'Cannot reach the server at ${ApiConfig.baseUrl}. Make sure the backend is running.',
        );
      }
    }
  }
}
