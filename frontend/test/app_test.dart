import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/app.dart';

void main() {
  testWidgets('keempat tab membuka layar yang benar', (tester) async {
    await tester.pumpWidget(const GandenginApp());
    await tester.pumpAndSettle();

    const tabs = {
      'Produk': 'Pencarian program afiliasi yang cocok dengan niche.',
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
