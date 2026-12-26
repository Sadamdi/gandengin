import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'program.dart';

class ProgramRepository {
  const ProgramRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  static String _path(String id) =>
      '${id.startsWith('own_') ? '/my-programs' : '/programs'}/${Uri.encodeComponent(id)}';

  Future<List<Program>> search(String keyword) async => readItems(
    await _api.get('/programs', query: {'q': keyword}),
    Program.fromJson,
  );

  Future<Program> get(String id) async =>
      Program.fromJson(await _api.get(_path(id)) as Json);

  /// Produk yang ditambahkan pengguna sendiri.
  Future<List<Program>> own() async =>
      readItems(await _api.get('/my-programs'), Program.fromJson);

  /// [id] kosong berarti produk baru.
  Future<Program> saveOwn(Json fields, {String? id}) async {
    final data = id == null
        ? await _api.post('/my-programs', fields)
        : await _api.patch(_path(id), fields);
    _changes.announce();
    return Program.fromJson(data as Json);
  }

  Future<void> removeOwn(String id) async {
    await _api.delete(_path(id));
    _changes.announce();
  }
}
