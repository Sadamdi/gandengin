import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'script.dart';

class ScriptRepository {
  const ScriptRepository(this._api, this._changes);

  /// Pemeriksaan membaca naskah satu per satu aturan, jadi lebih lama dari biasa.
  static const _checkTimeout = Duration(seconds: 75);

  final ApiClient _api;
  final DataChanges _changes;

  Future<List<Script>> list() async =>
      readItems(await _api.get('/scripts'), Script.fromJson);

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
}
