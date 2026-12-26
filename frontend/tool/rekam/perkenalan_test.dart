import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/core/widgets/hook_slider.dart';

import '../../test/fake_api.dart';
import 'perekam.dart';

void main() => testWidgets('perkenalan', (tester) async {
  ingat(perkenalan: false);
  final p = await Perekam.buka(
    tester,
    'perkenalan',
    FakeServer((_, _) => {'items': <Object>[]}),
    pembuka: true,
  );
  await p.rekam(5.6);
  await p.ketuk(find.text('Lanjut'));
  await p.rekam(1.4);
  final kait = tester.getTopLeft(find.byType(HookSlider));
  await p.geser(kait + const Offset(30, 30), 230);
  await p.rekam(1.8);
  await p.ketuk(find.text('Lanjut'));
  await p.rekam(5.6);
  await p.ketuk(find.text('Mulai pakai'));
  await p.rekam(1);
  expect(find.text('Coba tanpa daftar'), findsOneWidget);
  await p.selesai();
});
