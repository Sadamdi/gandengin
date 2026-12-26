import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_client.dart';
import '../../../core/app_scope.dart';
import '../../../core/json.dart';
import 'connection.dart';

class ConnectionRepository {
  const ConnectionRepository(this._api, this._changes);

  final ApiClient _api;
  final DataChanges _changes;

  Future<Connection?> getEmail() async {
    final items = await _api.get('/connections') as Json;
    final values = items['items']! as List<Object?>;
    for (final item in values) {
      final connection = Connection.fromJson(item! as Json);
      if (connection.provider == 'email') return connection;
    }
    return null;
  }

  Future<void> authorizeEmail() async {
    final data = await _api.post('/connections/email/authorize') as Json;
    final url = Uri.parse(data['authorizeUrl']! as String);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw const ApiException(
        'LAUNCH_FAILED',
        'Halaman izin email tidak bisa dibuka.',
      );
    }
    _changes.announce();
  }

  Future<Connection> disconnectEmail() async {
    final data = await _api.delete('/connections/email');
    _changes.announce();
    return Connection.fromJson(data as Json);
  }
}
