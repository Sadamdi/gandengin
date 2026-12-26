import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'commission.dart';

class CommissionRepository {
  const CommissionRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<CommissionSummary> summary() async => CommissionSummary(
    readItems(await _api.get('/commissions'), Commission.fromJson),
  );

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
