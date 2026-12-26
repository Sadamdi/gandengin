import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'commission.dart';

class CommissionRepository {
  const CommissionRepository(this._api, this._changes);

  static const _writeTimeout = Duration(seconds: 75);

  final ApiClient _api;
  final DataChanges _changes;

  Future<CommissionSummary> summary() async => CommissionSummary(
    readItems(await _api.get('/commissions'), Commission.fromJson),
  );

  Future<Commission> get(String id) async =>
      (await summary()).entries.firstWhere(
        (entry) => entry.id == id,
        orElse: () => throw const ApiException(
          'NOT_FOUND',
          'Catatan komisi tidak ditemukan.',
        ),
      );

  Future<Commission> writeAppeal(
    String id, {
    required String notice,
    required String explanation,
    String? scriptId,
  }) async {
    final data = await _api.post('/commissions/$id/appeal', {
      'notice': notice,
      'explanation': explanation,
      'scriptId': ?scriptId,
    }, _writeTimeout);
    _changes.announce();
    return Commission.fromJson(data as Json);
  }

  Future<void> save(Commission entry) async {
    entry.id.isEmpty
        ? await _api.post('/commissions', entry.toJson())
        : await _api.patch('/commissions/${entry.id}', entry.toJson());
    _changes.announce();
  }

  Future<void> remove(Commission entry) async {
    await _api.delete('/commissions/${entry.id}');
    _changes.announce();
  }
}
