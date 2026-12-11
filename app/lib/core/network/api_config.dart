/// API settings passed with `--dart-define`, never committed.
abstract final class ApiConfig {
  /// e.g. `--dart-define=API_BASE_URL=https://cafe.example.com/api/v1`.
  /// The default suits the iOS simulator against a local Laravel server;
  /// the Android emulator needs `http://10.0.2.2:8000/api/v1`.
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 30);
}
