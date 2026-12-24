import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/app.dart';

import 'fake_api.dart';

void main() {
  testWidgets('keempat tab membuka layar yang benar', (tester) async {
    await tester.pumpWidget(
      GandenginApp(apiClient: fakeApi((_) => {'items': <Object>[]})),
    );
    await tester.pumpAndSettle();

    const tabs = {
      'Produk': 'Program tidak ditemukan. Coba kata lain.',
      'Studio': 'Naskah konten, cek klaim, dan video sederhana.',
      'Persetujuan': 'Email dan aksi lain yang menunggu keputusanmu.',
      'Beranda': 'Ringkasan tugas agen dan tenggat terdekat.',
    };
    for (final MapEntry(key: label, value: plan) in tabs.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(plan), findsOneWidget, reason: label);
    }
  });
}
