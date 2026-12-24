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

  Future<Object?> get(String path) =>
      _send(() => _client.get(Uri.parse('$baseUrl$path')));

  Future<Object?> post(String path, Map<String, Object?> body) => _send(
    () => _client.post(
      Uri.parse('$baseUrl$path'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(body),
    ),
  );

  void close() => _client.close();

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('TIMEOUT', 'Server terlalu lama menjawab.');
    } on http.ClientException {
      throw const ApiException('NETWORK', 'Tidak bisa terhubung ke server.');
    }

    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      body = null;
    }
    if (body case {'success': true, 'data': final data}) return data;
    if (body case {
      'success': false,
      'error': {'code': final String code, 'message': final String message},
    }) {
      throw ApiException(code, message);
    }
    throw const ApiException('BAD_RESPONSE', 'Jawaban server tidak dikenali.');
  }
}
