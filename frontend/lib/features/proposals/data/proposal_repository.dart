import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import '../../approvals/data/approval.dart';
import 'proposal.dart';

class ProposalRepository {
  const ProposalRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<Proposal> get(String id) async =>
      Proposal.fromJson(await _api.get('/proposals/$id') as Json);

  /// Jawaban server bisa hilang di jalan padahal drafnya sudah tersimpan. Kalau
  /// isi di server sama dengan yang dikirim, bentroknya bukan bentrok.
  Future<Proposal> save(
    Proposal current, {
    required String recipientEmail,
    required String subject,
    required String body,
  }) async {
    try {
      return await _put(current, recipientEmail, subject, body);
    } on ApiException catch (error) {
      if (error.code != 'CONFLICT') rethrow;
      final latest = await get(current.id);
      final same =
          (latest.recipientEmail ?? '') == recipientEmail &&
          latest.subject == subject &&
          latest.body == body;
      if (!same) rethrow;
      _changes.announce();
      return latest;
    }
  }

  Future<Proposal> _put(
    Proposal current,
    String recipientEmail,
    String subject,
    String body,
  ) async {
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
