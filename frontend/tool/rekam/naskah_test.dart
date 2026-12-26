import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/fake_api.dart';
import 'data.dart';
import 'perekam.dart';

void main() => testWidgets('naskah', (tester) async {
  ingat(perkenalan: true);
  var diperiksa = false, dibetulkan = false;
  final p = await Perekam.buka(
    tester,
    'naskah',
    FakeServer(
      (route, _) => switch (route) {
        'GET /me' => user,
        'GET /scripts' => {
          'items': [naskah(diperiksa: diperiksa, dibetulkan: dibetulkan)],
        },
        'GET /scripts/scr_1' => naskah(
          diperiksa: diperiksa,
          dibetulkan: dibetulkan,
        ),
        'PATCH /scripts/scr_1' => naskah(
          diperiksa: diperiksa = false,
          dibetulkan: dibetulkan = true,
        ),
        'POST /scripts/scr_1/check' => Future.delayed(
          const Duration(milliseconds: 1500),
          () => naskah(diperiksa: diperiksa = true),
        ),
        _ => {'items': <Object>[]},
      },
      token: 'uji',
    ),
  );
  await p.rekam(1);
  await p.ketuk(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Studio'),
    ),
  );
  await p.rekam(1);
  await p.ketuk(find.text('Dapur Nusa (contoh)'));
  await p.rekam(1.2);
  await p.ketuk(find.text('Periksa'));
  await p.rekam(3.4);
  await p.ketuk(find.text('Ubah kalimat'));
  await p.rekam(0.8);
  await p.ketik(find.byType(TextField), kalimatBaru);
  await p.rekam(0.3);
  await p.ketuk(find.text('Simpan adegan'));
  await p.rekam(1.2);
  await p.ketuk(find.text('Mode baca'));
  await p.rekam(1);
  await p.ketuk(find.byTooltip('Jalankan naskah'));
  await p.rekam(7);
  await p.selesai();
});
