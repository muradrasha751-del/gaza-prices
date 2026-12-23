import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'failures.dart';
import 'result.dart';

/// Thin HTTP wrapper. Knows nothing about prices, only JSON in and out.
class ApiClient {
  final http.Client _http;
  final String baseUrl;

  ApiClient(this._http, {this.baseUrl = AppConfig.apiBase});

  Future<Result<Map<String, dynamic>>> get(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl/api$path').replace(queryParameters: query);
    return _send(() => _http.get(uri));
  }

  Future<Result<Map<String, dynamic>>> post(String path, Map<String, dynamic> body) {
    final uri = Uri.parse('$baseUrl/api$path');
    return _send(() => _http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        ));
  }

  Future<Result<Map<String, dynamic>>> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(AppConfig.requestTimeout);
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) return const Err(UnknownFailure());
      if (res.statusCode >= 200 && res.statusCode < 300) return Ok(decoded);
      return Err(failureFromCode(res.statusCode, '${decoded['error'] ?? 'unknown'}'));
    } on TimeoutException {
      return const Err(TimeoutFailure());
    } on http.ClientException {
      // Also covers no-internet on Android (the http package wraps SocketException).
      return const Err(NetworkFailure());
    } on FormatException {
      return const Err(UnknownFailure());
    }
  }
}
