import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'run.dart';

class RunRepository {
  const RunRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<List<Run>> list() async =>
      readItems(await _api.get('/runs'), Run.fromJson);

  Future<Run> get(String id) async =>
      Run.fromJson(await _api.get('/runs/$id') as Json);

  Future<Run> findPrograms(String niche) =>
      _start({'kind': 'find_programs', 'niche': niche});

  Future<Run> draftProposal(String programId, String creatorProfile) => _start({
    'kind': 'draft_proposal',
    'programId': programId,
    'creatorProfile': creatorProfile,
  });

  Future<Run> draftScript(String programId, int seconds) => _start({
    'kind': 'draft_script',
    'programId': programId,
    'durationSeconds': seconds,
  });

  Future<Run> _start(Json task) async {
    final run = Run.fromJson(await _api.post('/runs', task) as Json);
    _changes.announce();
    return run;
  }
}
