import 'dart:async';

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

  Future<Script> saveScene(Script script, Scene changed) async {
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
