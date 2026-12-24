import '../../../core/api/api_client.dart';
import 'program.dart';

class ProgramRepository {
  const ProgramRepository(this._api);

  final ApiClient _api;

  Future<List<Program>> search(String keyword) async {
    final data = await _api.get('/programs', query: {'q': keyword});
    final items = (data! as Map<String, Object?>)['items']! as List<Object?>;
    return [
      for (final item in items) Program.fromJson(item! as Map<String, Object?>),
    ];
  }

  Future<Program> get(String id) async {
    final data = await _api.get('/programs/${Uri.encodeComponent(id)}');
    return Program.fromJson(data! as Map<String, Object?>);
  }
}
