import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gandengin/app.dart';
import 'package:gandengin/core/session/intro_setting.dart';
import 'package:gandengin/core/widgets/art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/fake_api.dart';

/// Mengatur apakah perkenalan sudah pernah dilihat.
void ingat({required bool perkenalan}) =>
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({IntroSetting.key: perkenalan});

/// Menjalankan aplikasi dengan data contoh dan menyimpan setiap bingkainya.
/// Hasilnya `build/rekam/<nama>/0001.png` dan `sentuh.json`.
class Perekam {
  Perekam._(this.tester, this._folder);

  static const laju = 30;
  static const ukuran = Size(390, 844);

  final WidgetTester tester;
  final Directory _folder;
  final _batas = GlobalKey();
  final _sentuhan = <List<num>>[];
  int _bingkai = 0;
  Offset? _jari;

  static Future<Perekam> buka(
    WidgetTester tester,
    String nama,
    FakeServer server, {
    bool pembuka = false,
  }) async {
    await pasangHuruf();
    // Bayangan asli, bukan garis tebal pengganti yang dipakai tes.
    debugDisableShadows = false;
    final folder = Directory('build/rekam/$nama');
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    folder.createSync(recursive: true);
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = ukuran * 2
      ..padding = const FakeViewPadding(top: 80, bottom: 40)
      ..viewPadding = const FakeViewPadding(top: 80, bottom: 40);
    addTearDown(tester.view.reset);
    final perekam = Perekam._(tester, folder);
    await tester.pumpWidget(
      RepaintBoundary(
        key: perekam._batas,
        child: GandenginApp(services: server.services, animateSplash: pembuka),
      ),
    );
    await pasangGambar(tester);
    return perekam;
  }

  /// Gambar dibaca di luar waktu tiruan tes, jadi harus dimuat lebih dulu.
  static Future<void> pasangGambar(WidgetTester tester) async {
    final konteks = tester.element(find.byType(GandenginApp));
    await tester.runAsync(
      () => Future.wait([
        for (final art in Art.values)
          precacheImage(AssetImage(art.path), konteks),
      ]),
    );
  }

  static Future<void> pasangHuruf() async {
    final daftar =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final keluarga in daftar.cast<Map<String, Object?>>()) {
      final pemuat = FontLoader(keluarga['family']! as String);
      for (final huruf in (keluarga['fonts']! as List).cast<Map>()) {
        pemuat.addFont(rootBundle.load(huruf['asset'] as String));
      }
      await pemuat.load();
    }
  }

  /// Merekam selama [detik].
  Future<void> rekam(double detik) async {
    for (var i = 0; i < (detik * laju).round(); i++) {
      await tester.pump(const Duration(microseconds: 1000000 ~/ laju));
      await _simpan();
    }
  }

  Future<void> _simpan() async {
    final batas =
        _batas.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    _bingkai++;
    if (_jari case final jari?) _sentuhan.add([_bingkai, jari.dx, jari.dy]);
    final nama = '$_bingkai'.padLeft(4, '0');
    await tester.runAsync(() async {
      final gambar = await batas.toImage(pixelRatio: 2);
      final isi = await gambar.toByteData(format: ui.ImageByteFormat.png);
      gambar.dispose();
      File('${_folder.path}/$nama.png')
          .writeAsBytesSync(isi!.buffer.asUint8List());
    });
  }

  Future<void> ketuk(Finder sasaran) async {
    _jari = tester.getCenter(sasaran.first);
    final jari = await tester.startGesture(_jari!);
    await rekam(0.12);
    await jari.up();
    _jari = null;
  }

  /// Menggeser [sasaran] ke kanan sejauh [jarak], melambat di ujungnya.
  Future<void> geser(Offset mulai, double jarak, {double detik = 1}) async {
    final langkah = (detik * laju).round();
    _jari = mulai;
    final jari = await tester.startGesture(mulai);
    await rekam(0.15);
    for (var i = 1; i <= langkah; i++) {
      _jari =
          mulai + Offset(jarak * Curves.easeInOut.transform(i / langkah), 0);
      await jari.moveTo(_jari!);
      await rekam(1 / laju);
    }
    await jari.up();
    _jari = null;
  }

  /// Mengisi [sasaran] huruf demi huruf.
  Future<void> ketik(Finder sasaran, String teks) async {
    for (var i = 1; i <= teks.length; i++) {
      await tester.enterText(sasaran.first, teks.substring(0, i));
      await rekam(1 / laju);
    }
  }

  Future<void> selesai() async {
    File(
      '${_folder.path}/sentuh.json',
    ).writeAsStringSync(jsonEncode({'bingkai': _bingkai, 'sentuh': _sentuhan}));
    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }
}
