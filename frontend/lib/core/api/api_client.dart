import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiException implements Exception {
  const ApiException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'ApiException($code): $message';
}

/// Membuka amplop `{success, data}` atau `{success, error}` dari backend.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = AppConfig.apiBaseUrl})
    : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  final http.Client _client;
  final String baseUrl;

  /// Diisi setelah login. Simpan salinannya di penyimpanan aman, bukan di log.
  String? token;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, [Map<String, Object?>? body]) =>
      _send('POST', path, body: body);

  Future<Object?> patch(String path, Map<String, Object?> body) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  void close() => _client.close();

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri);
    if (token case final token?) {
      request.headers['authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('TIMEOUT', 'Server terlalu lama menjawab.');
    } on http.ClientException {
      throw const ApiException('NETWORK', 'Tidak bisa terhubung ke server.');
    }

    Object? envelope;
    try {
      envelope = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      envelope = null;
    }
    if (envelope case {'success': true, 'data': final data}) return data;
    if (envelope case {
      'success': false,
      'error': {'code': final String code, 'message': final String message},
    }) {
      throw ApiException(code, message);
    }
    throw const ApiException('BAD_RESPONSE', 'Jawaban server tidak dikenali.');
  }
}
