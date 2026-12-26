import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import '../../approvals/data/approval.dart';
import 'proposal.dart';

class ProposalRepository {
  const ProposalRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<List<Proposal>> list() async =>
      readItems(await _api.get('/proposals'), Proposal.fromJson);

  Future<Proposal> get(String id) async =>
      Proposal.fromJson(await _api.get('/proposals/$id') as Json);

  Future<Proposal> save(
    Proposal current, {
    required String recipientEmail,
    required String subject,
    required String body,
  }) async {
    final data = await _api.patch('/proposals/${current.id}', {
      'version': current.version,
      if (recipientEmail.isNotEmpty) 'recipientEmail': recipientEmail,
      'subject': subject,
      'body': body,
    });
    _changes.announce();
    return Proposal.fromJson(data as Json);
  }

  Future<Approval> submit(String id) async {
    final data = await _api.post('/proposals/$id/submit');
    _changes.announce();
    return Approval.fromJson(data as Json);
  }
}
