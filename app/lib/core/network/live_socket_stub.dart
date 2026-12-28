import 'live_socket.dart';

/// Platforms without `dart:io` refresh on a timer instead.
Future<LiveSocket?> openLiveSocket(Uri uri) async => null;
