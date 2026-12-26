import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/app.dart';
import 'package:go_router/go_router.dart';

import '../../test/fake_api.dart';
import '../rekam/data.dart';
import '../rekam/perekam.dart';

/// Memotret semua layar dengan data contoh, terang dan gelap, tanpa HP.
/// Hasilnya `build/layar/<tema>/<nama>.png`.
void main() {
  final batas = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Perekam.pasangHuruf();
  });

  Future<void> buka(
    WidgetTester tester,
    Brightness tema,
    Responder jawab, {
    String? token = 'uji',
    bool kenal = true,
  }) async {
    ingat(perkenalan: kenal);
    debugDisableShadows = false;
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = Perekam.ukuran * 2
      ..padding = const FakeViewPadding(top: 80, bottom: 40)
      ..viewPadding = const FakeViewPadding(top: 80, bottom: 40);
    tester.platformDispatcher.platformBrightnessTestValue = tema;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      RepaintBoundary(
        key: batas,
        child: GandenginApp(
          services: FakeServer(jawab, token: token).services,
          animateSplash: false,
        ),
      ),
    );
    await Perekam.pasangGambar(tester);
  }

  Future<void> diam(WidgetTester tester) async {
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> potret(WidgetTester tester, Brightness tema, String nama) async {
    await diam(tester);
    final gambar =
        batas.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final hasil = await gambar.toImage(pixelRatio: 2);
      final isi = await hasil.toByteData(format: ui.ImageByteFormat.png);
      File('build/layar/${tema.name}/$nama.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(isi!.buffer.asUint8List());
    });
  }

  Future<void> tutup(WidgetTester tester) async {
    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  Object? isi(String route) => switch (route) {
    'GET /me' => user,
    'GET /programs?q' => {'items': semuaProgram},
    'GET /my-programs' => {
      'items': [sepatu],
    },
    'GET /my-programs/own_1' => sepatu,
    'GET /programs/contoh-dapur-nusa' => dapur,
    'GET /programs/contoh-kulit-teduh' => kulit,
    'GET /runs' => {
      'items': [cari(4)],
    },
    'GET /runs/run_1' => cari(4),
    'GET /runs/run_2' => cari(2),
    'GET /scripts' => {
      'items': [terjadwal],
    },
    'GET /scripts/scr_1' => terjadwal,
    'GET /scripts/scr_2' => naskah(diperiksa: true, dibetulkan: true),
    'GET /approvals' => {
      'items': [persetujuan('pending'), persetujuan('approved')],
    },
    'GET /approvals?status=pending' => {'items': <Object>[]},
    'GET /approvals/apv_1' => persetujuan('pending'),
    'GET /commissions' => {
      'items': [...ditahan, ...komisi],
    },
    _ => {'items': <Object>[]},
  };

  for (final tema in Brightness.values) {
    testWidgets('isi ${tema.name}', (tester) async {
      await buka(tester, tema, (route, _) => isi(route));
      await potret(tester, tema, '01-beranda');
      for (final (nomor, tab) in ['Cari', 'Studio', 'Izin', 'Komisi'].indexed) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await potret(tester, tema, '0${nomor + 2}-${tab.toLowerCase()}');
      }
      final konteks = tester.element(find.byType(NavigationBar));
      for (final MapEntry(key: nama, value: alamat) in {
        '06-program': '/program/contoh-kulit-teduh',
        '07-produkku': '/program/own_1',
        '08-hasil': '/tugas/run_1',
        '09-bekerja': '/tugas/run_2',
        '10-izin-surat': '/persetujuan/apv_1',
        '11-naskah': '/naskah/scr_1',
        '12-baca': '/naskah/scr_2/baca',
        '13-caption': '/cek-caption',
        '14-akun': '/akun',
      }.entries) {
        unawaited(konteks.push(alamat));
        await potret(tester, tema, nama);
        konteks.pop();
        await diam(tester);
      }
      unawaited(konteks.push('/naskah/scr_1'));
      await diam(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await potret(tester, tema, '16-caption-jadwal');
      konteks.pop();
      await diam(tester);
      for (final (nomor, id) in ['kms_banding', 'kms_ditahan'].indexed) {
        unawaited(konteks.push('/komisi/$id/banding'));
        await potret(tester, tema, '${17 + nomor}-banding');
        konteks.pop();
        await diam(tester);
      }
      await tester.tap(find.text('Catat komisi'));
      await potret(tester, tema, '15-lembar-komisi');
      await tutup(tester);
    });

    testWidgets('kosong ${tema.name}', (tester) async {
      await buka(
        tester,
        tema,
        (route, _) => switch (route) {
          'GET /me' => user,
          'GET /approvals?status=pending' => {
            'items': [persetujuan('pending')],
          },
          _ => {'items': <Object>[]},
        },
      );
      await potret(tester, tema, '20-beranda-izin');
      for (final (nomor, tab) in ['Cari', 'Studio', 'Izin', 'Komisi'].indexed) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await potret(tester, tema, '2${nomor + 1}-${tab.toLowerCase()}-kosong');
      }
      await tutup(tester);
    });

    testWidgets('masuk ${tema.name}', (tester) async {
      await buka(tester, tema, (route, _) => isi(route), token: null);
      await potret(tester, tema, '30-masuk');
      await tutup(tester);
    });
  }
}
