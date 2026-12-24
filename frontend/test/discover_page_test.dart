import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/core/api/api_client.dart';
import 'package:gandengin/core/api/api_scope.dart';
import 'package:gandengin/features/discover/discover_page.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_api.dart';

const _program = {
  'id': 'contoh-dapur',
  'source': 'sample',
  'isSample': true,
  'name': 'Dapur (contoh)',
  'category': 'Dapur',
  'summary': 'Wajan',
  'commission': {'type': 'one-time', 'label': '12%', 'percent': 12},
  'cookieDays': null,
  'verified': false,
  'restrictions': <String>[],
  'signupUrl': null,
};

Widget _page(ApiClient api) => ApiScope(
  client: api,
  child: const MaterialApp(home: Scaffold(body: DiscoverPage())),
);

void main() {
  testWidgets('menampilkan hasil dan mengirim kata kunci', (tester) async {
    final keywords = <String?>[];
    final api = fakeApi((request) {
      final keyword = request.url.queryParameters['q'];
      keywords.add(keyword);
      return {
        'items': [if (keyword != 'kosong') _program],
      };
    });
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('Dapur (contoh)'), findsOneWidget);
    expect(find.textContaining('Data contoh'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kosong');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(keywords, ['', 'kosong']);
    expect(find.textContaining('tidak ditemukan'), findsOneWidget);
  });

  testWidgets('bisa mencoba lagi setelah gagal', (tester) async {
    var calls = 0;
    final api = ApiClient(
      baseUrl: 'http://uji',
      client: MockClient((_) async {
        calls++;
        if (calls == 1) throw http.ClientException('putus');
        return http.Response('{"success":true,"data":{"items":[]}}', 200);
      }),
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('Tidak bisa terhubung ke server.'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak ditemukan'), findsOneWidget);
  });
}
