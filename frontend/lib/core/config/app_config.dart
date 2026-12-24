/// Alamat API diisi saat build dengan --dart-define=API_BASE_URL=...
/// 10.0.2.2 adalah alamat komputer dari dalam emulator Android.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000/api/v1',
  );
}
