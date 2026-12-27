import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/core/session/intro_setting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'harness.dart';
import 'samples.dart' as samples;

/// Papan klip palsu. Isinya dibaca dari nilai yang dikembalikan.
List<String> watchClipboard(WidgetTester tester) {
  final copied = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return copied;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({IntroSetting.key: true}));

  /// Server dengan satu naskah yang berubah mengikuti permintaan.
  Future<(FakeServer, List<Map<String, Object?>>)> openScript(
    WidgetTester tester,
    Map<String, Object?> script,
  ) async {
    var current = script;
    final plans = <Map<String, Object?>>[];
    final fake = await open(
      tester,
      server({
        'GET /scripts': (_) => {
          'items': [current],
        },
        'GET /scripts/scr_1': (_) => current,
        'POST /scripts/scr_1/caption': (_) =>
            current = {...current, 'caption': samples.caption},
        'PATCH /scripts/scr_1/schedule': (body) {
          plans.add(body);
          return current = {
            ...current,
            'publishAt': body['publishAt'],
            'publishedAt': body['published'] == true
                ? '2026-12-27T03:00:00.000Z'
                : null,
          };
        },
      }),
    );
    await openTab(tester, 'Studio');
    await tapText(tester, '1 adegan');
    return (fake, plans);
  }

  testWidgets('caption dibuat dari naskah lalu disalin dengan tagarnya', (
    tester,
  ) async {
    final copied = watchClipboard(tester);
    await openScript(tester, samples.script());
    await tapText(tester, 'Buat caption');
    await tapText(tester, 'Salin caption');
    expect(copied, [
      'Dapur kecil tetap enak dipakai masak.\n\n#dapurkecil #anakkos #masak',
    ]);
    expect(find.text('Tulis ulang caption'), findsOneWidget);
  });

  testWidgets('jadwal disimpan, diingatkan, lalu ditandai tayang', (
    tester,
  ) async {
    final (fake, plans) = await openScript(tester, samples.script());
    await tapText(tester, 'Atur jadwal');
    // Bulan depan supaya waktunya selalu belum lewat.
    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tapText(tester, 'OKE');
    await tapText(tester, 'OKE');

    final at = DateTime.parse(plans.single['publishAt']! as String).toLocal();
    expect((at.day, at.hour, at.minute), (15, 19, 0));
    expect(fake.reminders.upcoming.single.at, at);
    expect(fake.reminders.upcoming.single.programName, 'Dapur Nusa');

    await tapText(tester, 'Tandai sudah tayang');
    expect(find.text('Sudah tayang'), findsOneWidget);
    expect(plans.last['published'], true);
    expect(fake.reminders.upcoming, isEmpty);
  });

  testWidgets('jadwal yang lewat ditandai di Studio dan tidak diingatkan', (
    tester,
  ) async {
    final (fake, plans) = await openScript(tester, samples.plannedScript);
    expect(fake.reminders.upcoming, isEmpty);
    await tapText(tester, 'Hapus jadwal');
    expect(plans.single['publishAt'], isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal tayang'), findsNothing);
  });

  testWidgets('pengingat membuka naskahnya dan hilang setelah keluar', (
    tester,
  ) async {
    final planned = {
      ...samples.script(),
      'publishAt': '2999-01-02T12:00:00.000Z',
      'publishedAt': null,
    };
    final fake = await open(
      tester,
      server({
        'GET /scripts': (_) => {
          'items': [planned],
        },
        'GET /scripts/scr_1': (_) => planned,
      }),
    );
    fake.reminders.value = 'scr_1';
    await tester.pumpAndSettle();
    expect(find.text('Naskah'), findsOneWidget);
    expect(fake.reminders.value, isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openTab(tester, 'Studio');
    expect(find.text('Jadwal tayang'), findsOneWidget);
    expect(fake.reminders.upcoming, hasLength(1));
    await fake.services.session.logout();
    await tester.pumpAndSettle();
    expect(fake.reminders.upcoming, isEmpty);
  });

  testWidgets('surat banding disusun, diubah, lalu disalin', (tester) async {
    final copied = watchClipboard(tester);
    Map<String, Object?>? sent;
    var entry = samples.commissions.last;
    await open(
      tester,
      server({
        'GET /commissions': (_) => {
          'items': [samples.commissions.first, entry],
        },
        'GET /scripts': (_) => {
          'items': [samples.script()],
        },
        'POST /commissions/kms_2/appeal': (body) {
          sent = body;
          return entry = samples.appealed;
        },
      }),
    );
    await openTab(tester, 'Komisi');
    await tapText(tester, 'Susun surat banding');
    await tapText(tester, 'Susun surat');
    expect(find.text('Salin alasan yang ditulis platform.'), findsOneWidget);
    expect(sent, isNull);

    await tester.enterText(
      find.byType(TextField).at(0),
      'Ditahan karena retur',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Pembeli sudah menerima barangnya',
    );
    await tapText(tester, 'Tanpa naskah');
    await tester.tap(find.text('Dapur Nusa, 30 detik').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Susun surat');
    expect(sent, {
      'notice': 'Ditahan karena retur',
      'explanation': 'Pembeli sudah menerima barangnya',
      'scriptId': 'scr_1',
    });

    expect(find.text('Alasan retur belum dijawab.'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Berkas video mentah'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Surat yang sudah kuubah');
    await tapText(tester, 'Salin');
    expect(copied, ['Surat yang sudah kuubah']);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Buka surat banding'), findsOneWidget);
  });
}
