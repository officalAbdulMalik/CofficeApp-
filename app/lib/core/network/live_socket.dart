/// One open live-update connection.
final class LiveSocket {
  const LiveSocket({
    required this.messages,
    required this.send,
    required this.close,
  });

  final Stream<Object?> messages;
  final void Function(String text) send;
  final Future<void> Function() close;
}

/// Opens a socket, or returns null where sockets aren't available.
typedef LiveSocketConnector = Future<LiveSocket?> Function(Uri uri);
