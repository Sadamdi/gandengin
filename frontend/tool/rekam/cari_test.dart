import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/fake_api.dart';
import 'data.dart';
import 'perekam.dart';

void main() {
  setUp(() => ingat(perkenalan: true));

  testWidgets('cari', (tester) async {
    var selesai = -1;
    final p = await Perekam.buka(
      tester,
      'cari',
      FakeServer(
        (route, _) => switch (route) {
          'GET /me' => user,
          'POST /runs' => cari(0),
          'GET /runs/run_1' => cari(++selesai),
          'GET /programs/contoh-dapur-nusa' => dapur,
          _ => {'items': <Object>[]},
        },
        token: 'uji',
      ),
    );
    await p.rekam(1.6);
    await p.ketik(find.byType(TextField), 'alat masak kos');
    await p.rekam(0.3);
    await p.ketuk(find.byTooltip('Suruh agent mencari'));
    await p.rekam(8.4);
    await p.ketuk(find.text('Dapur Nusa (contoh)'));
    await p.rekam(1.6);
    expect(find.text('Buat proposal'), findsOneWidget);
    await p.selesai();
  });
}
