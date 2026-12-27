import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import '../../../core/reminders.dart';
import 'script.dart';

class ScriptRepository {
  const ScriptRepository(this._api, this._changes, this._reminders);

  /// Pemeriksaan membaca naskah satu per satu aturan, jadi lebih lama dari biasa.
  /// Menulis caption juga diakhiri pemeriksaan.
  static const _checkTimeout = Duration(seconds: 75);

  final ApiClient _api;
  final DataChanges _changes;
  final Reminders _reminders;

  Future<List<Script>> list() async {
    final scripts = readItems(await _api.get('/scripts'), Script.fromJson);
    unawaited(_remind(scripts));
    return scripts;
  }

  /// Menyamakan pengingat di HP ini dengan jadwal di server.
  Future<void> _remind(List<Script> scripts) async {
    try {
      await _reminders.replaceAll([
        for (final script in planned(scripts))
          if (!script.isLate)
            Reminder(
              scriptId: script.id,
              programName: script.programName,
              at: script.publishAt!,
            ),
      ]);
    } on PlatformException {
      // Jadwalnya tetap terlihat di Studio walau HP menolak pengingat.
    }
  }

  /// Yang belum tayang, paling dekat dulu.
  static List<Script> planned(List<Script> scripts) =>
      scripts.where((script) => script.isPlanned).toList()
        ..sort((a, b) => a.publishAt!.compareTo(b.publishAt!));

  Future<Script> get(String id) async =>
      Script.fromJson(await _api.get('/scripts/$id') as Json);

  /// Jawaban server bisa hilang di jalan padahal adegannya sudah tersimpan.
  /// Kalau begitu, menyimpan lagi ditolak karena versinya lama. Isinya dibanding
  /// dulu supaya hanya perubahan dari tempat lain yang dianggap bentrok.
  Future<Script> saveScene(Script script, Scene changed) async {
    try {
      return await _putScene(script, changed);
    } on ApiException catch (error) {
      if (error.code != 'CONFLICT') rethrow;
      final latest = await get(script.id);
      _changes.announce();
      final stored = _sceneText(latest, changed.id);
      if (stored == jsonEncode(changed.toJson())) return latest;
      if (stored != _sceneText(script, changed.id)) rethrow;
      return _putScene(latest, changed);
    }
  }

  static String? _sceneText(Script script, String id) {
    for (final scene in script.scenes) {
      if (scene.id == id) return jsonEncode(scene.toJson());
    }
    return null;
  }

  Future<Script> _putScene(Script script, Scene changed) async {
    final data = await _api.patch('/scripts/${script.id}', {
      'version': script.version,
      'scenes': [
        for (final scene in script.scenes)
          (scene.id == changed.id ? changed : scene).toJson(),
      ],
    });
    _changes.announce();
    return Script.fromJson(data as Json);
  }

  Future<Script> check(String id) async {
    final data = await _api.post('/scripts/$id/check', null, _checkTimeout);
    _changes.announce();
    return Script.fromJson(data as Json);
  }

  Future<void> writeCaption(String id) async {
    await _api.post('/scripts/$id/caption', null, _checkTimeout);
    _changes.announce();
  }

  /// [at] null menghapus jadwalnya.
  Future<void> schedule(
    String id,
    DateTime? at, {
    bool published = false,
  }) async {
    await _api.patch('/scripts/$id/schedule', {
      'publishAt': at?.toUtc().toIso8601String(),
      'published': published,
    });
    // Memuat ulang daftar juga memperbarui pengingat.
    await list();
    _changes.announce();
  }
}
