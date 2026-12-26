import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/app.dart';

import 'fake_api.dart';
import 'samples.dart' as samples;

/// Jawaban bawaan. [overrides] mengganti alamat tertentu.
Responder server([
  Map<String, Object? Function(Map<String, Object?>)>? overrides,
]) => (route, body) {
  if (overrides?[route] case final answer?) return answer(body);
  return switch (route) {
    'GET /me' => samples.user,
    'GET /programs?q' => {
      'items': [samples.program],
    },
    'GET /programs/contoh-dapur' => samples.program,
    _ when route.startsWith('GET /') => {'items': <Object>[]},
    _ => <String, Object?>{},
  };
};

Future<FakeServer> open(
  WidgetTester tester,
  Responder respond, {
  String? token = 'token-uji',
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  // Tanpa animasi berulang, pumpAndSettle bisa selesai.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final fake = FakeServer(respond, token: token);
  await tester.pumpWidget(
    GandenginApp(services: fake.services, animateSplash: false),
  );
  await tester.pumpAndSettle();
  return fake;
}

/// Menggulir sampai [text] terlihat. Isi daftar yang jauh belum dibuat.
Future<void> reveal(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await reveal(tester, text);
  await tester.ensureVisible(find.text(text).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}
