import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/core/widgets/hook_slider.dart';

import '../../test/fake_api.dart';
import 'data.dart';
import 'perekam.dart';

void main() {
  setUp(() => ingat(perkenalan: true));

  testWidgets('setuju', (tester) async {
    final p = await Perekam.buka(
      tester,
      'setuju',
      FakeServer(
        (route, _) => switch (route) {
          'GET /me' => user,
          'GET /approvals?status=pending' => {
            'items': [persetujuan('pending')],
          },
          'GET /approvals/apv_1' => persetujuan('pending'),
          'POST /approvals/apv_1/decision' => persetujuan('approved'),
          _ => {'items': <Object>[]},
        },
        token: 'uji',
      ),
    );
    await p.rekam(2.2);
    await p.ketuk(find.text('Menunggu keputusanmu'));
    await p.rekam(1.6);
    final kait = tester.getTopLeft(find.byType(HookSlider));
    await p.geser(kait + const Offset(30, 34), 300, detik: 1.3);
    await p.rekam(2.8);
    expect(find.text('Izinmu tercatat'), findsOneWidget);
    await p.selesai();
  });
}
