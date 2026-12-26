import '../../core/api/api_client.dart';
import '../../core/json.dart';
import '../studio/data/script.dart';

class ClaimRepository {
  const ClaimRepository(this._api);

  static const _timeout = Duration(seconds: 75);

  final ApiClient _api;

  /// Teksnya tidak disimpan di server.
  Future<List<Finding>> check(String text, {String? programId}) async {
    final data = await _api.post('/claims/check', {
      'text': text,
      'programId': ?programId,
    }, _timeout);
    return [
      for (final finding in (data! as Json)['findings']! as List<Object?>)
        Finding.fromJson(finding! as Json),
    ];
  }
}
