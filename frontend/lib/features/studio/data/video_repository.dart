import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'video.dart';

class VideoRepository {
  const VideoRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<Video> render(String scriptId) async {
    final data = await _api.post('/videos/render', {'scriptId': scriptId});
    _changes.announce();
    return Video.fromJson(data as Json);
  }

  Future<Video> get(String id) async =>
      Video.fromJson(await _api.get('/videos/$id') as Json);

  Future<Video> cancel(String id) async {
    final data = await _api.post('/videos/$id/cancel');
    _changes.announce();
    return Video.fromJson(data as Json);
  }

  Future<Uri> signedUrl(String id) async {
    final data = await _api.get('/videos/$id/signed-url') as Json;
    return Uri.parse(data['url']! as String);
  }
}
