import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import 'program.dart';

class ProgramRepository {
  const ProgramRepository(this._api);

  final ApiClient _api;

  Future<List<Program>> search(String keyword, {String? category}) async =>
      readItems(
        await _api.get(
          '/programs',
          query: {
            'q': keyword,
            ...?category == null ? null : {'category': category},
          },
        ),
        Program.fromJson,
      );

  Future<Program> get(String id) async => Program.fromJson(
    await _api.get('/programs/${Uri.encodeComponent(id)}') as Json,
  );
}
