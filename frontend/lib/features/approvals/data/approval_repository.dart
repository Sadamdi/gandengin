import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'approval.dart';

class ApprovalRepository {
  const ApprovalRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<List<Approval>> list() async =>
      readItems(await _api.get('/approvals'), Approval.fromJson);

  Future<List<Approval>> pending() async => readItems(
    await _api.get('/approvals', query: {'status': 'pending'}),
    Approval.fromJson,
  );

  Future<Approval> get(String id) async =>
      Approval.fromJson(await _api.get('/approvals/$id') as Json);

  Future<Approval> approve(Approval approval) => _decide(approval, 'approve');

  Future<Approval> reject(Approval approval, String reason) =>
      _decide(approval, 'reject', reason);

  Future<Approval> _decide(
    Approval approval,
    String decision, [
    String reason = '',
  ]) async {
    final data = await _api.post('/approvals/${approval.id}/decision', {
      'decision': decision,
      'contentHash': approval.contentHash,
      if (reason.isNotEmpty) 'reason': reason,
    });
    _changes.announce();
    return Approval.fromJson(data as Json);
  }
}
