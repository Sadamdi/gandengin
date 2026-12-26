import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';

/// Kalimat untuk pengguna saat kamera tidak bisa dipakai.
class RecorderProblem implements Exception {
  const RecorderProblem(this.message);
  final String message;
}

/// Kamera di belakang naskah. Hasilnya disimpan ke galeri HP dan tidak pernah
/// diunggah.
class Recorder extends ChangeNotifier with WidgetsBindingObserver {
  static const album = 'Gandengin';

  CameraController? _camera;
  List<CameraDescription> _cameras = const [];
  int _index = 0;
  bool _busy = false;

  CameraController? get camera => _camera;
  bool get isOpen => _camera?.value.isInitialized ?? false;
  bool get isRecording => _camera?.value.isRecordingVideo ?? false;
  bool get canSwitch => _cameras.length > 1 && !isRecording && !_busy;

  Future<void> open() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw const RecorderProblem('Tidak ada kamera di HP ini.');
      }
      final front = _cameras.indexWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );
      _index = front < 0 ? 0 : front;
      await _start();
      WidgetsBinding.instance
        ..removeObserver(this)
        ..addObserver(this);
    } on CameraException catch (error) {
      throw RecorderProblem(_describe(error));
    } on RecorderProblem {
      rethrow;
    } on Exception {
      throw const RecorderProblem('Kamera tidak bisa dibuka.');
    }
  }

  static String _describe(CameraException error) => switch (error.code) {
    'CameraAccessDenied' ||
    'CameraAccessDeniedWithoutPrompt' ||
    'CameraAccessRestricted' =>
      'Kamera belum diizinkan. Nyalakan izinnya di pengaturan HP.',
    'AudioAccessDenied' ||
    'AudioAccessDeniedWithoutPrompt' ||
    'AudioAccessRestricted' =>
      'Mikrofon belum diizinkan. Nyalakan izinnya di pengaturan HP.',
    _ => 'Kamera tidak bisa dibuka. Tutup aplikasi lain yang memakainya.',
  };

  Future<void> _start() async {
    final camera = CameraController(_cameras[_index], ResolutionPreset.high);
    _camera = camera;
    try {
      await camera.initialize();
    } on CameraException {
      _camera = null;
      await camera.dispose();
      rethrow;
    }
    notifyListeners();
  }

  Future<void> switchCamera() async {
    if (!canSwitch) return;
    _busy = true;
    try {
      _index = (_index + 1) % _cameras.length;
      await _release();
      await _start();
    } on CameraException catch (error) {
      throw RecorderProblem(_describe(error));
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> record() async {
    try {
      await _camera!.startVideoRecording();
    } on CameraException {
      throw const RecorderProblem('Rekaman tidak bisa dimulai. Coba lagi.');
    }
    notifyListeners();
  }

  /// Menghentikan rekaman lalu menyimpannya ke galeri.
  Future<void> save() async {
    final XFile file;
    try {
      file = await _camera!.stopVideoRecording();
    } on CameraException {
      throw const RecorderProblem('Rekaman tidak tersimpan. Coba lagi.');
    } finally {
      notifyListeners();
    }
    // Nama sementaranya tidak selalu berakhiran jenis berkasnya.
    final path = file.path.endsWith('.mp4') ? file.path : '${file.path}.mp4';
    try {
      if (path != file.path) await File(file.path).rename(path);
      if (!await Gal.hasPermission(toAlbum: true)) {
        await Gal.requestPermission(toAlbum: true);
      }
      await Gal.putVideo(path, album: album);
    } on GalException {
      throw const RecorderProblem(
        'Galeri menolak videonya. Periksa izin dan sisa ruang HP.',
      );
    } finally {
      final saved = File(path);
      if (saved.existsSync()) saved.deleteSync();
    }
  }

  Future<void> _release() async {
    final camera = _camera;
    _camera = null;
    notifyListeners();
    await camera?.dispose();
  }

  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    await _release();
  }

  /// Android mengambil kameranya begitu aplikasi ditinggalkan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _camera != null) {
      unawaited(_release());
    } else if (state == AppLifecycleState.resumed &&
        _camera == null &&
        _cameras.isNotEmpty) {
      _start().catchError((Object _) => notifyListeners());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final camera = _camera;
    _camera = null;
    unawaited(camera?.dispose());
    super.dispose();
  }
}
