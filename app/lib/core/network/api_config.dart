/// API settings passed with `--dart-define`, never committed.
abstract final class ApiConfig {
  /// e.g. `--dart-define=API_BASE_URL=https://cafe.example.com/api/v1`.
  /// The default suits the iOS simulator against the local Node server;
  /// the Android emulator needs `http://10.0.2.2:3000/api/v1`.
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 30);

  /// Live update socket next to the API: `wss://…/api/v1/realtime`.
  static Uri realtimeUri([String base = baseUrl]) {
    final api = Uri.parse(base);
    return api.replace(
      scheme: api.scheme == 'https' ? 'wss' : 'ws',
      path: '${api.path}/realtime',
    );
  }

  /// A page on the café website, which the same server hosts.
  static Uri siteUri(String path, [String base = baseUrl]) =>
      Uri.parse(base).replace(path: path);
}
