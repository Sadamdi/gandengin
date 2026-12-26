import '../../../core/json.dart';

enum ConnectionStatus { connected, disconnected }

class Connection {
  const Connection({
    required this.provider,
    required this.status,
    required this.mode,
    required this.accountEmail,
    required this.scopes,
  });

  factory Connection.fromJson(Json json) => Connection(
    provider: json['provider']! as String,
    status: ConnectionStatus.values.byName(json['status']! as String),
    mode: json['mode']! as String,
    accountEmail: json['accountEmail'] as String?,
    scopes: [
      for (final scope in json['scopes']! as List<Object?>) scope! as String,
    ],
  );

  final String provider;
  final ConnectionStatus status;
  final String mode;
  final String? accountEmail;
  final List<String> scopes;

  bool get isConnected => status == ConnectionStatus.connected;
  bool get isDemo => mode == 'demo';
}
