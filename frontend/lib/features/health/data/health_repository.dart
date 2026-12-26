import '../../../core/api/api_client.dart';
import '../../../core/json.dart';

class Health {
  const Health({required this.status, required this.service});

  factory Health.fromJson(Json json) => Health(
    status: json['status']! as String,
    service: json['service']! as String,
  );

  final String status;
  final String service;

  bool get isHealthy => status == 'ok';
}

class HealthRepository {
  const HealthRepository(this._api);

  final ApiClient _api;

  Future<Health> get() async =>
      Health.fromJson(await _api.get('/health') as Json);
}
