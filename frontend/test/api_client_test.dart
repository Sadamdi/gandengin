import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gandengin/core/api/api_client.dart';

ApiClient clientFor(String body, [int status = 200]) => ApiClient(
  baseUrl: 'http://uji',
  client: MockClient((_) async => http.Response(body, status)),
);

Matcher failsWith(String code) =>
    throwsA(isA<ApiException>().having((e) => e.code, 'code', code));

void main() {
  test('mengembalikan data dari amplop sukses', () async {
    final data = await clientFor('{"success":true,"data":{"status":"ok"}}')
        .get('/health');
    expect(data, {'status': 'ok'});
  });

  test('meneruskan kode galat dari backend', () {
    final api = clientFor(
      '{"success":false,"error":{"code":"NOT_FOUND","message":"x"}}',
      404,
    );
    expect(api.get('/x'), failsWith('NOT_FOUND'));
  });

  test('menandai jawaban yang bukan amplop API', () {
    expect(clientFor('<html>', 502).get('/x'), failsWith('BAD_RESPONSE'));
  });

  test('menandai server yang tidak terjangkau', () {
    final api = ApiClient(
      baseUrl: 'http://uji',
      client: MockClient((_) async => throw http.ClientException('putus')),
    );
    expect(api.get('/x'), failsWith('NETWORK'));
  });

  test('mengirim token dan isi permintaan', () async {
    late http.Request sent;
    final api = ApiClient(
      baseUrl: 'http://uji',
      client: MockClient((request) async {
        sent = request;
        return http.Response('{"success":true,"data":null}', 200);
      }),
    )..token = 'abc';
    await api.patch('/proposals/1', {'version': 2});
    expect(sent.method, 'PATCH');
    expect(sent.headers['authorization'], 'Bearer abc');
    expect(sent.body, '{"version":2}');
  });
}
