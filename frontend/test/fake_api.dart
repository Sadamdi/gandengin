import 'dart:convert';

import 'package:gandengin/core/api/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Klien API untuk tes. [respond] menerima permintaan dan mengembalikan `data`.
ApiClient fakeApi(Object? Function(http.Request request) respond) => ApiClient(
  baseUrl: 'http://uji',
  client: MockClient((request) async {
    final body = jsonEncode({'success': true, 'data': respond(request)});
    return http.Response.bytes(utf8.encode(body), 200);
  }),
);
