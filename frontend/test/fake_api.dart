import 'dart:async';
import 'dart:convert';

import 'package:gandengin/core/api/api_client.dart';
import 'package:gandengin/core/app_scope.dart';
import 'package:gandengin/core/reminders.dart';
import 'package:gandengin/core/session/session.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Jawaban galat dari server palsu.
class ApiFailure {
  const ApiFailure(this.status, this.code, this.message);

  final int status;
  final String code;
  final String message;
}

typedef Responder = FutureOr<Object?> Function(
  String route,
  Map<String, Object?> body,
);

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}

class FakeReminders extends Reminders {
  List<Reminder> upcoming = const [];
  bool allowed = true;

  @override
  Future<void> listen() async {}
  @override
  Future<bool> allow() async => allowed;
  @override
  Future<void> replaceAll(List<Reminder> next) async => upcoming = next;
}

/// Server palsu. [respond] menerima "METODE /alamat" dan mengembalikan isi `data`
/// atau [ApiFailure]. Semua permintaan dicatat di [requests].
class FakeServer {
  FakeServer(this.respond, {String? token}) : tokens = MemoryTokenStore(token);

  Responder respond;
  final MemoryTokenStore tokens;
  final reminders = FakeReminders();
  final requests = <String>[];

  late final services = AppServices(
    tokens: tokens,
    reminders: reminders,
    api: ApiClient(baseUrl: 'http://uji', client: MockClient(_handle)),
  );

  Future<http.Response> _handle(http.Request request) async {
    final url = request.url;
    final route =
        '${request.method} ${url.path}${url.hasQuery ? '?${url.query}' : ''}';
    requests.add(route);
    final body = request.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(request.body) as Map<String, Object?>;
    // Jawaban boleh ditunda, untuk melihat keadaan memuat.
    final result = await respond(route, body);
    if (result is ApiFailure) {
      return _json(result.status, {
        'success': false,
        'error': {'code': result.code, 'message': result.message},
      });
    }
    return _json(200, {'success': true, 'data': result});
  }

  http.Response _json(int status, Object body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);
}
