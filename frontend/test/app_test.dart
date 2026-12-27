import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/core/session/intro_setting.dart';
import 'package:gandengin/core/widgets/hook_slider.dart';
import 'package:gandengin/core/widgets/step_chain.dart';
import 'package:gandengin/features/account/avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'harness.dart';
import 'samples.dart' as samples;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({IntroSetting.key: true}));

  group('masuk', () {
    testWidgets('akun coba menyimpan token dan membuka Beranda', (
      tester,
    ) async {
      Object? sent;
      final fake = await open(
        tester,
        server({
          'POST /auth/guest': (body) {
            sent = body['name'];
            return {'token': 'baru', 'user': samples.user};
          },
        }),
        token: null,
      );
      expect(find.text('Masuk'), findsOneWidget);

      await tapText(tester, 'Coba tanpa daftar');
      await tapText(tester, 'Mulai mencoba');
      expect(find.text('Tulis minimal 2 huruf.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'Rani');
      await tapText(tester, 'Mulai mencoba');
      expect(sent, 'Rani');
      expect(fake.tokens.token, 'baru');
      expect(find.text('Mau promosi apa hari ini?'), findsOneWidget);
    });

    testWidgets('kesalahan server tampil dan tidak menyimpan token', (
      tester,
    ) async {
      final fake = await open(
        tester,
        server({
          'POST /auth/login': (_) => const ApiFailure(
            401,
            'UNAUTHORIZED',
            'Email atau kata sandi salah.',
          ),
        }),
        token: null,
      );
      await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
      await tester.enterText(find.byType(TextFormField).last, 'salah');
      await tapText(tester, 'Masuk');
      expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
      expect(fake.tokens.token, isNull);
    });

    testWidgets('sesi yang ditolak server kembali ke halaman masuk', (
      tester,
    ) async {
      final fake = await open(
        tester,
        server({
          'GET /runs': (_) =>
              const ApiFailure(401, 'UNAUTHORIZED', 'Silakan masuk dulu.'),
        }),
      );
      expect(find.textContaining('Sesimu sudah berakhir'), findsOneWidget);
      expect(fake.tokens.token, isNull);
    });
  });

  testWidgets('kelima tab punya keadaan kosong yang mengarahkan', (
    tester,
  ) async {
    await open(tester, server());
    const tabs = {
      'Beranda': 'Mau promosi apa hari ini?',
      'Cari': 'Dapur Nusa',
      'Studio': 'Belum ada naskah',
      'Izin': 'Belum ada yang perlu izinmu',
      'Komisi': 'Belum ada catatan',
    };
    for (final MapEntry(key: label, value: text) in tabs.entries) {
      await openTab(tester, label);
      expect(find.text(text), findsOneWidget, reason: label);
    }
  });

  testWidgets('tugas pencarian menampilkan langkah lalu hasil dan alasannya', (
    tester,
  ) async {
    var polls = 0;
    await open(
      tester,
      server({
        'POST /runs': (body) {
          expect(body, {'kind': 'find_programs', 'niche': 'alat masak kos'});
          return samples.run(status: 'running');
        },
        'GET /runs/run_1': (_) => ++polls < 2
            ? samples.run(status: 'running')
            : samples.run(result: samples.recommendations),
      }),
    );
    await tester.enterText(find.byType(TextField), 'alat masak kos');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byType(StepChain), findsOneWidget);
    expect(find.text('Alat: search_programs'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('1 program cocok'), findsOneWidget);
    expect(find.textContaining('Cocok untuk dapur kecil.'), findsOneWidget);
    expect(find.text('Pilihan utama'), findsOneWidget);
    expect(find.text('Syarat tidak tercatat'), findsOneWidget);
    expect(find.text('Contoh'), findsOneWidget);
  });

  testWidgets(
    'tugas yang selesai sebelum sempat dipantau tetap membuka hasilnya',
    (tester) async {
      await open(
        tester,
        server({
          'POST /runs': (_) =>
              samples.run(kind: 'draft_script', status: 'running'),
          'GET /runs/run_1': (_) => samples.run(
            kind: 'draft_script',
            result: {'kind': 'draft_script', 'scriptId': 'scr_1'},
          ),
          'GET /scripts/scr_1': (_) => samples.script(),
        }),
      );
      await openTab(tester, 'Cari');
      await tapText(tester, 'Dapur Nusa');
      await tapText(tester, 'Buat naskah video');
      await tapText(tester, 'Tulis naskah');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Risiko tinggi: Klaim berlebihan'), findsOneWidget);
    },
  );

  testWidgets('proposal harus punya penerima sebelum diajukan', (tester) async {
    Map<String, Object?>? saved;
    final fake = await open(
      tester,
      server({
        'GET /runs': (_) => {
          'items': [
            samples.run(
              kind: 'draft_proposal',
              result: {'kind': 'draft_proposal', 'proposalId': 'prp_1'},
            ),
          ],
        },
        'GET /proposals/prp_1': (_) => samples.proposal(),
        'PATCH /proposals/prp_1': (body) {
          saved = body;
          return samples.proposal(recipient: 'brand@example.com', version: 2);
        },
        'POST /proposals/prp_1/submit': (_) => samples.approval(),
        'GET /approvals/apv_1': (_) => samples.approval(),
      }),
    );
    await tapText(tester, 'Mencari alat masak kos');
    await tapText(tester, 'Minta dikirim');
    expect(find.text('Tulis email yang lengkap.'), findsOneWidget);
    expect(fake.requests, isNot(contains('POST /proposals/prp_1/submit')));

    await tester.enterText(
      find.byType(TextFormField).first,
      'brand@example.com',
    );
    await tapText(tester, 'Minta dikirim');
    expect(saved!['version'], 1);
    expect(find.text('Periksa sebelum dikirim'), findsOneWidget);
  });

  group('persetujuan', () {
    Responder pending(
      Map<String, Object? Function(Map<String, Object?>)> more,
    ) => server({
      'GET /approvals?status=pending': (_) => {
        'items': [samples.approval()],
      },
      'GET /approvals/apv_1': (_) => samples.approval(),
      ...more,
    });
    const decide = 'POST /approvals/apv_1/decision';

    testWidgets('hanya geseran penuh yang mengirim, dengan sidik jari isinya', (
      tester,
    ) async {
      Object? sent;
      final fake = await open(
        tester,
        pending({
          decide: (body) {
            sent = body;
            return samples.approval('approved');
          },
        }),
      );
      expect(find.text('Satu email menunggu izinmu'), findsOneWidget);
      // Pembaca layar mendengar kartunya sebagai tombol tersendiri.
      expect(
        find.bySemanticsLabel(RegExp('^Menunggu keputusanmu')),
        findsOneWidget,
      );
      await tapText(tester, 'Tawaran ulasan');
      expect(find.text('Halo tim Dapur Nusa.'), findsOneWidget);
      expect(find.textContaining('Mode simulasi'), findsOneWidget);

      await tester.tap(find.byType(HookSlider));
      await tester.pumpAndSettle();
      final start = tester.getTopLeft(find.byType(HookSlider));
      await tester.dragFrom(start + const Offset(30, 34), const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(fake.requests, isNot(contains(decide)));

      await tester.dragFrom(start + const Offset(30, 34), const Offset(330, 0));
      await tester.pumpAndSettle();
      expect(sent, {'decision': 'approve', 'contentHash': samples.contentHash});
      expect(find.text('Izinmu tercatat'), findsOneWidget);
      expect(find.textContaining('Ini simulasi'), findsOneWidget);
    });

    testWidgets('surat tetap di belakang selama halaman izin memudar masuk', (
      tester,
    ) async {
      final fake = await open(
        tester,
        pending({decide: (_) => samples.approval('approved')}),
      );
      // Kedipannya hanya ada kalau animasinya menyala sejak halaman dibuka.
      final features = tester.platformDispatcher;
      features.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pump();
      await tester.tap(find.text('Tawaran ulasan'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final letter = find.text('Halo tim Dapur Nusa.');
      final loads = fake.requests.where((r) => r == 'GET /approvals/apv_1');
      expect(letter, findsOneWidget);
      expect(loads, hasLength(1));

      final start = tester.getTopLeft(find.byType(HookSlider));
      await tester.dragFrom(start + const Offset(30, 34), const Offset(330, 0));
      final done = find.text('Izinmu tercatat');
      for (var i = 0; i < 150 && done.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(milliseconds: 40));
      expect(done, findsOneWidget);
      expect(letter, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(letter, findsNothing);
      // Sekali saat dibuka, sekali karena izinnya berubah. Lebih dari itu
      // berarti halaman lama dibuat ulang saat berganti.
      expect(loads, hasLength(2));

      features.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('izin yang jawabannya hilang bisa digeser lagi', (
      tester,
    ) async {
      var status = 'pending';
      await open(
        tester,
        pending({
          'GET /approvals/apv_1': (_) => samples.approval(status),
          decide: (_) {
            if (status == 'approved') {
              return const ApiFailure(409, 'CONFLICT', 'Sudah tidak berlaku.');
            }
            status = 'approved';
            return const ApiFailure(502, 'NETWORK', 'Sambungan putus.');
          },
        }),
      );
      await tapText(tester, 'Tawaran ulasan');
      final start = tester.getTopLeft(find.byType(HookSlider));
      for (final text in ['Sambungan putus.', 'Izinmu tercatat']) {
        await tester.dragFrom(
          start + const Offset(30, 34),
          const Offset(330, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('kait kembali kalau server menolak isi yang berubah', (
      tester,
    ) async {
      await open(
        tester,
        pending({
          decide: (_) => const ApiFailure(409, 'CONFLICT', 'Isinya berbeda.'),
        }),
      );
      await tapText(tester, 'Tawaran ulasan');
      final start = tester.getTopLeft(find.byType(HookSlider));
      await tester.dragFrom(start + const Offset(30, 34), const Offset(330, 0));
      await tester.pumpAndSettle();
      expect(find.text('Isinya berbeda.'), findsOneWidget);
      expect(find.byType(HookSlider), findsOneWidget);
    });

    testWidgets('menolak mengirim alasan', (tester) async {
      Object? sent;
      await open(
        tester,
        pending({
          decide: (body) {
            sent = body;
            return samples.approval('rejected');
          },
        }),
      );
      await tapText(tester, 'Tawaran ulasan');
      await tapText(tester, 'Tolak');
      await tester.enterText(find.byType(TextField).last, 'Belum pas');
      await tapText(tester, 'Tolak email');
      expect(sent, containsPair('reason', 'Belum pas'));
      expect(find.textContaining('Email ditolak'), findsOneWidget);
    });
  });

  testWidgets('temuan naskah tampil di adegannya dan bisa diperbaiki', (
    tester,
  ) async {
    Map<String, Object?>? saved;
    var current = samples.script();
    await open(
      tester,
      server({
        'GET /scripts': (_) => {
          'items': [current],
        },
        'GET /scripts/scr_1': (_) => current,
        'PATCH /scripts/scr_1': (body) {
          saved = body;
          return current = samples.script(checked: false, version: 2);
        },
      }),
    );
    await openTab(tester, 'Studio');
    await tapText(tester, '1 temuan perlu dilihat');
    expect(find.text('Risiko tinggi: Klaim berlebihan'), findsOneWidget);

    await tapText(tester, 'Ubah kalimat');
    await tester.enterText(find.byType(TextField).at(0), 'Mudah dibersihkan.');
    await tapText(tester, 'Simpan adegan');
    final scenes = saved!['scenes']! as List<Object?>;
    expect(scenes.single, containsPair('narration', 'Mudah dibersihkan.'));
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Belum diperiksa'), findsOneWidget);

    await tapText(tester, 'Rekam');
    expect(find.text('Pas 30 detik'), findsOneWidget);
  });

  testWidgets('pesan gagal di lembar bawah tampil di lembarnya', (
    tester,
  ) async {
    await open(
      tester,
      server({
        'GET /scripts/scr_1': (_) => samples.script(),
        'GET /scripts': (_) => {
          'items': [samples.script()],
        },
        'PATCH /scripts/scr_1': (_) =>
            const ApiFailure(500, 'INTERNAL', 'Server sedang sibuk.'),
      }),
    );
    await openTab(tester, 'Studio');
    await tapText(tester, '1 temuan perlu dilihat');
    await tapText(tester, 'Ubah kalimat');
    await tester.enterText(find.byType(TextField).at(0), 'Mudah dibersihkan.');
    await tapText(tester, 'Simpan adegan');

    final message = find.text('Server sedang sibuk.');
    expect(message.hitTestable(), findsOneWidget);
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: message),
      findsOneWidget,
    );
    expect(find.text('Mudah dibersihkan.'), findsOneWidget);
  });

  group('jawaban penyimpanan hilang di jalan', () {
    /// Penyimpanan pertama sampai di server, tetapi jawabannya tidak kembali.
    Future<List<Map<String, Object?>>> saveTwice(
      WidgetTester tester, {
      required String onServer,
    }) async {
      final saves = <Map<String, Object?>>[];
      Map<String, Object?> version(int number, String narration) {
        final script = samples.script(checked: false, version: number);
        final scenes = script['scenes']! as List<Object?>;
        return {
          ...script,
          'scenes': [
            {...scenes.first! as Map<String, Object?>, 'narration': narration},
          ],
        };
      }

      var current = samples.script();
      await open(
        tester,
        server({
          'GET /scripts/scr_1': (_) => current,
          'GET /scripts': (_) => {
            'items': [current],
          },
          'PATCH /scripts/scr_1': (body) {
            saves.add(body);
            if (saves.length == 1) {
              current = version(2, onServer);
              return const ApiFailure(502, 'NETWORK', 'Sambungan putus.');
            }
            if (body['version'] != current['version']) {
              return const ApiFailure(409, 'CONFLICT', 'Naskah sudah berubah.');
            }
            return current;
          },
        }),
      );
      await openTab(tester, 'Studio');
      await tapText(tester, '1 temuan perlu dilihat');
      await tapText(tester, 'Ubah kalimat');
      await tester.enterText(find.byType(TextField).at(0), 'Mudah dicuci.');
      await tapText(tester, 'Simpan adegan');
      expect(find.text('Sambungan putus.'), findsOneWidget);
      await tapText(tester, 'Simpan adegan');
      return saves;
    }

    testWidgets('menekan simpan lagi dianggap berhasil', (tester) async {
      await saveTwice(tester, onServer: 'Mudah dicuci.');
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.textContaining('Mudah dicuci.'), findsOneWidget);
    });

    testWidgets('perubahan dari tempat lain tidak ditimpa', (tester) async {
      final saves = await saveTwice(tester, onServer: 'Tulisan lain.');
      expect(find.text('Naskah sudah berubah.'), findsOneWidget);
      expect(saves, hasLength(2));
    });
  });

  testWidgets('pesan singkat tidak menutupi tombol di bawah', (tester) async {
    await open(
      tester,
      server({
        'GET /scripts/scr_1': (_) => samples.script(),
        'POST /scripts/scr_1/check': (_) => samples.script(),
      }),
    );
    tester.view
      ..padding = const FakeViewPadding(bottom: 48)
      ..viewPadding = const FakeViewPadding(bottom: 48);
    unawaited(tester.element(find.byType(NavigationBar)).push('/naskah/scr_1'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Periksa lagi');
    expect(find.text('1 temuan perlu dilihat.'), findsOneWidget);
    await tapText(tester, 'Rekam');
    expect(find.byTooltip('Jalankan naskah'), findsOneWidget);
    expect(find.text('1 temuan perlu dilihat.'), findsNothing);
  });

  testWidgets('perkenalan tampil sekali dan geserannya bisa dicoba', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, server(), token: null);
    expect(find.text('Agent yang mencari programnya'), findsOneWidget);

    await tapText(tester, 'Lanjut');
    final start = tester.getTopLeft(find.byType(HookSlider));
    await tester.dragFrom(start + const Offset(30, 30), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Begitu caranya'), findsOneWidget);

    await tapText(tester, 'Lanjut');
    await tapText(tester, 'Mulai pakai');
    expect(find.text('Coba tanpa daftar'), findsOneWidget);
    final saved = await SharedPreferences.getInstance();
    expect(saved.getBool(IntroSetting.key), isTrue);
  });

  testWidgets('hapus akun butuh dua ketukan lalu keluar', (tester) async {
    final fake = await open(tester, server());
    unawaited(tester.element(find.byType(NavigationBar)).push('/akun'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Hapus akun dan semua isinya');
    expect(fake.requests, isNot(contains('DELETE /me')));
    await tapText(tester, 'Ketuk sekali lagi untuk menghapus');
    expect(fake.requests, contains('DELETE /me'));
    expect(find.text('Akunmu dan semua isinya sudah dihapus.'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('perkenalan bisa dibuka lagi dari Akun', (tester) async {
    await open(tester, server());
    await tester.tap(find.byType(AccountButton));
    await tester.pumpAndSettle();
    await tapText(tester, 'Lihat perkenalan lagi');
    await tapText(tester, 'Lewati');
    expect(find.text('Lihat perkenalan lagi'), findsOneWidget);
  });

  testWidgets('mode baca menghitung mundur dan bisa dibatalkan', (
    tester,
  ) async {
    const camera = MethodChannel('plugins.flutter.io/camera');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      camera,
      (_) async => <Object>[],
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        camera,
        null,
      ),
    );
    await open(tester, server({'GET /scripts/scr_1': (_) => samples.script()}));
    final context = tester.element(find.byType(NavigationBar));
    unawaited(context.push('/naskah/scr_1/baca'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Jalankan naskah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Batalkan hitungan'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Jalankan naskah'), findsOneWidget);

    await tester.tap(find.byTooltip('Jalankan naskah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3100));
    await tester.pump();
    expect(find.byTooltip('Jeda'), findsOneWidget);
    await tester.tap(find.byTooltip('Jeda'));
    await tester.pumpAndSettle();
  });

  testWidgets('tombol di lembar bawah tidak tertimpa navigasi HP', (
    tester,
  ) async {
    await open(tester, server());
    tester.view
      ..padding = const FakeViewPadding(bottom: 48)
      ..viewPadding = const FakeViewPadding(bottom: 48);
    await openTab(tester, 'Cari');
    await tapText(tester, 'Dapur Nusa');
    await tapText(tester, 'Buat naskah video');
    expect(
      tester.getBottomRight(find.text('Tulis naskah')).dy,
      lessThan(844 - 48 - 16),
    );
  });

  testWidgets('produk sendiri bisa ditambah lalu dibuatkan naskah', (
    tester,
  ) async {
    Map<String, Object?>? saved, task;
    var own = <Object>[];
    await open(
      tester,
      server({
        'GET /my-programs': (_) => {'items': own},
        'POST /my-programs': (body) {
          saved = body;
          own = [samples.ownProgram];
          return samples.ownProgram;
        },
        'GET /my-programs/own_1': (_) => samples.ownProgram,
        'POST /runs': (body) {
          task = body;
          return samples.run(kind: 'draft_script', status: 'running');
        },
        'GET /runs/run_1': (_) => samples.run(
          kind: 'draft_script',
          result: {'kind': 'draft_script', 'scriptId': 'scr_1'},
        ),
        'GET /scripts/scr_1': (_) => samples.script(),
      }),
    );
    await openTab(tester, 'Cari');
    await tapText(tester, 'Tambah produkmu');
    await tapText(tester, 'Simpan produk');
    expect(find.text('Tulis nama produknya.'), findsOneWidget);

    Future<void> fill(int index, String text) => tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .at(index),
      text,
    );
    await fill(0, 'Sepatu lari ringan');
    await tapText(tester, 'Olahraga');
    await fill(2, '7,5');
    await fill(3, 'Dilarang pamer hasil\n\nHarga sesuai halaman');
    await fill(4, 'toko.example/sepatu');
    await tapText(tester, 'Simpan produk');
    expect(saved, {
      'name': 'Sepatu lari ringan',
      'category': 'Olahraga',
      'summary': '',
      'commissionPercent': 7.5,
      'restrictions': ['Dilarang pamer hasil', 'Harga sesuai halaman'],
      'productUrl': 'https://toko.example/sepatu',
    });

    await tapText(tester, 'Sepatu lari ringan');
    // 7,5 persen dari sepuluh barang seharga seratus ribu.
    await reveal(tester, 'Rp75.000');
    expect(find.text('Rp75.000'), findsOneWidget);
    await reveal(tester, 'Dilarang pamer hasil');
    expect(find.text('Dilarang pamer hasil'), findsOneWidget);
    await tapText(tester, 'Buat naskah video');
    await tapText(tester, 'Tulis naskah');
    expect(task, containsPair('programId', 'own_1'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  group('cek caption', () {
    const check = 'POST /claims/check';

    testWidgets('menandai kalimat berisiko lalu bisa diubah', (tester) async {
      final sent = <Object?>[];
      await open(
        tester,
        server({
          check: (body) {
            sent.add(body['text']);
            return {
              'findings': sent.length == 1
                  ? samples.script()['findings']
                  : <Object>[],
            };
          },
        }),
      );
      await openTab(tester, 'Studio');
      await tapText(tester, 'Cek caption');
      await tapText(tester, 'Periksa caption');
      expect(find.text('Tulis atau tempel captionnya dulu.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Dijamin awet!');
      await tapText(tester, 'Periksa caption');
      expect(find.text('1 kalimat perlu dilihat'), findsOneWidget);
      expect(find.text('Risiko tinggi: Klaim berlebihan'), findsOneWidget);

      await tapText(tester, 'Ubah teks');
      await tester.enterText(find.byType(TextField), 'Kupakai tiap hari.');
      await tapText(tester, 'Periksa caption');
      expect(find.text('Tidak ada temuan'), findsOneWidget);
      expect(find.textContaining('Bukan jaminan lolos'), findsOneWidget);
      expect(sent, ['Dijamin awet!', 'Kupakai tiap hari.']);
    });

    testWidgets('teks dari aplikasi lain langsung terbuka', (tester) async {
      final fake = await open(tester, server());
      fake.services.sharedText.value = 'Dijamin murah';
      await tester.pumpAndSettle();
      expect(find.text('Dijamin murah'), findsOneWidget);
      expect(find.text('Periksa caption'), findsOneWidget);
      expect(fake.services.sharedText.value, isNull);
      expect(fake.requests, isNot(contains(check)));
    });
  });

  testWidgets('komisi dicatat, dijumlahkan, dan bisa dihapus', (tester) async {
    Map<String, Object?>? saved;
    var items = <Object>[];
    final fake = await open(
      tester,
      server({
        'GET /commissions': (_) => {'items': items},
        'POST /commissions': (body) {
          saved = body;
          items = samples.commissions;
          return items.first;
        },
        'DELETE /commissions/kms_2': (_) {
          items = [items.first];
          return <String, Object?>{};
        },
      }),
    );
    await openTab(tester, 'Komisi');
    await tapText(tester, 'Catat komisi pertama');
    await tapText(tester, 'Simpan');
    expect(find.text('Tulis jumlah komisinya.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Wajan Dapur Nusa');
    await tester.enterText(find.byType(TextField).at(1), '1250000');
    expect(find.text('1.250.000'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(2), '6250');
    await tapText(tester, 'Sudah cair');
    await tapText(tester, 'Simpan');
    expect(saved, containsPair('amount', 1250000));
    expect(saved, containsPair('deducted', 6250));
    expect(saved, containsPair('status', 'paid'));

    // Yang ditampilkan adalah komisi setelah dipotong.
    expect(find.text('Rp1.243.750'), findsWidgets);
    expect(find.text('Rp300.000'), findsWidgets);
    expect(find.text('Komisi bersih per bulan'), findsOneWidget);

    await tapText(tester, 'Sepatu lari');
    await tapText(tester, 'Hapus catatan');
    expect(fake.requests, isNot(contains('DELETE /commissions/kms_2')));
    await tapText(tester, 'Ketuk sekali lagi untuk menghapus');
    expect(fake.requests, contains('DELETE /commissions/kms_2'));
    expect(find.text('Sepatu lari'), findsNothing);
  });

  testWidgets('kamera yang tidak ada dijelaskan, naskah tetap bisa dibaca', (
    tester,
  ) async {
    const camera = MethodChannel('plugins.flutter.io/camera');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      camera,
      (_) async => <Object>[],
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        camera,
        null,
      ),
    );
    await open(tester, server({'GET /scripts/scr_1': (_) => samples.script()}));
    final context = tester.element(find.byType(NavigationBar));
    unawaited(context.push('/naskah/scr_1/baca'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nyalakan kamera'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada kamera di HP ini.'), findsOneWidget);
    expect(find.byTooltip('Jalankan naskah'), findsOneWidget);
  });

  testWidgets('Beranda tetap terbuka walau catatan komisi gagal dimuat', (
    tester,
  ) async {
    await open(
      tester,
      server({
        'GET /commissions': (_) =>
            const ApiFailure(500, 'INTERNAL', 'Galat server.'),
      }),
    );
    expect(find.text('Mau promosi apa hari ini?'), findsOneWidget);
    await openTab(tester, 'Komisi');
    expect(find.text('Galat server.'), findsOneWidget);
  });

  testWidgets('tetap rapi di layar kecil dengan huruf besar', (tester) async {
    final fake = await open(
      tester,
      server({
        'GET /approvals?status=pending': (_) => {
          'items': [samples.approval()],
        },
        'GET /approvals': (_) => {
          'items': [samples.approval(), samples.approval('approved')],
        },
        'GET /approvals/apv_1': (_) => samples.approval(),
        'GET /runs': (_) => {
          'items': [samples.run(result: samples.recommendations)],
        },
        'GET /runs/run_1': (_) => samples.run(result: samples.recommendations),
        'GET /scripts': (_) => {
          'items': [samples.plannedScript],
        },
        'GET /scripts/scr_1': (_) => samples.plannedScript,
        'GET /proposals/prp_1': (_) => samples.proposal(),
        'GET /my-programs': (_) => {
          'items': [samples.ownProgram],
        },
        'GET /my-programs/own_1': (_) => samples.ownProgram,
        'GET /commissions': (_) => {
          'items': [samples.commissions.first, samples.appealed],
        },
      }),
      size: const Size(320, 640),
      textScale: 1.5,
    );
    // Luapan tata letak otomatis menggagalkan tes.
    for (final tab in ['Cari', 'Studio', 'Izin', 'Komisi', 'Beranda']) {
      await openTab(tester, tab);
    }
    final context = tester.element(find.byType(NavigationBar));
    for (final path in [
      '/program/contoh-dapur',
      '/program/own_1',
      '/cek-caption',
      '/tugas/run_1',
      '/proposal/prp_1',
      '/persetujuan/apv_1',
      '/naskah/scr_1',
      '/naskah/scr_1/baca',
      '/riwayat',
      '/komisi/kms_1/banding',
      '/komisi/kms_2/banding',
      '/akun',
      '/perkenalan',
    ]) {
      unawaited(context.push(path));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
      context.pop();
      await tester.pumpAndSettle();
    }
    expect(fake.requests, isNotEmpty);
  });
}
