import 'dart:io';

import 'live_socket.dart';

/// Phones and tablets: a plain `dart:io` WebSocket.
Future<LiveSocket?> openLiveSocket(Uri uri) async {
  final socket = await WebSocket.connect(
    uri.toString(),
  ).timeout(const Duration(seconds: 10));
  // Notices a dead Wi-Fi link, which otherwise looks connected forever.
  socket.pingInterval = const Duration(seconds: 20);
  return LiveSocket(messages: socket, send: socket.add, close: socket.close);
}
