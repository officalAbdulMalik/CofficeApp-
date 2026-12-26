import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_controller.dart';
import '../storage/token_store.dart';
import 'api_config.dart';
import 'live_socket.dart';
import 'live_socket_stub.dart'
    if (dart.library.io) 'live_socket_io.dart'
    as platform;

/// Kinds of data the server announces changes for.
enum LiveTopic { orders, menu, branches, notifications, shifts }

/// Tells repositories when to fetch again (ADR-003). The server only says
/// what changed; the data itself always comes through the API.
abstract interface class LiveUpdates {
  /// A topic that changed, or null when everything may be out of date (a
  /// timer tick while the socket is down, or after reconnecting).
  Stream<LiveTopic?> get ticks;

  /// Announces a change this device just made, without waiting for the
  /// server's own message.
  void nudge(LiveTopic topic);

  /// Signs the connection in again after the session or branch changes.
  void reconnect();
}

/// Uses a socket while it works and falls back to a 5-second timer when it
/// doesn't. Stops completely while the app is in the background.
final class SocketLiveUpdates implements LiveUpdates {
  SocketLiveUpdates({
    required this.uri,
    required this.hello,
    this.connect = platform.openLiveSocket,
    this.pollEvery = const Duration(seconds: 5),
  });

  final Uri uri;

  /// First message on a new socket: who is listening.
  final Future<Map<String, Object?>> Function() hello;
  final LiveSocketConnector connect;
  final Duration pollEvery;

  /// Ticks between attempts while disconnected, and between safety refreshes
  /// while connected.
  static const _retryTicks = 3;
  static const _refreshTicks = 12;

  late final _ticks = StreamController<LiveTopic?>.broadcast(
    onListen: _start,
    onCancel: _stop,
  );
  AppLifecycleListener? _lifecycle;
  Timer? _timer;
  LiveSocket? _socket;
  StreamSubscription<Object?>? _messages;
  int _tick = 0;

  /// Bumped to abandon a connection attempt that is no longer wanted.
  int _generation = 0;
  bool _isConnected = false;

  @override
  Stream<LiveTopic?> get ticks => _ticks.stream;

  @override
  void nudge(LiveTopic topic) => _add(topic);

  @override
  void reconnect() {
    if (_timer == null) return;
    _disconnect();
    unawaited(_open());
  }

  void dispose() {
    _stop();
    unawaited(_ticks.close());
  }

  void _add(LiveTopic? topic) {
    if (!_ticks.isClosed) _ticks.add(topic);
  }

  void _start() {
    _lifecycle ??= AppLifecycleListener(onHide: _pause, onShow: _resume);
    _run();
  }

  void _stop() {
    _lifecycle?.dispose();
    _lifecycle = null;
    _pause();
  }

  void _run() {
    if (_timer != null) return;
    _tick = 0;
    _timer = Timer.periodic(pollEvery, (_) => _onTimer());
    unawaited(_open());
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
    _disconnect();
  }

  void _resume() {
    _run();
    _add(null);
  }

  void _onTimer() {
    _tick++;
    if (_isConnected) {
      if (_tick % _refreshTicks == 0) _add(null);
      return;
    }
    _add(null);
    if (_tick % _retryTicks == 0) unawaited(_open());
  }

  Future<void> _open() async {
    final generation = ++_generation;
    try {
      final socket = await connect(uri);
      if (socket == null) return;
      if (generation != _generation) return await socket.close();
      _socket = socket;
      _messages = socket.messages.listen(
        _onMessage,
        onError: (Object _) => _disconnect(),
        onDone: _disconnect,
        cancelOnError: true,
      );
      socket.send(jsonEncode(await hello()));
    } on Object {
      // Offline or refused; the timer keeps data fresh and tries again.
      if (generation == _generation) _disconnect();
    }
  }

  void _onMessage(Object? message) {
    if (message is! String) return;
    final Object? data;
    try {
      data = jsonDecode(message);
    } on FormatException {
      return;
    }
    final changed = data is Map ? data['changed'] : null;
    if (changed == 'connected') {
      _isConnected = true;
      return _add(null);
    }
    for (final topic in LiveTopic.values) {
      if (topic.name == changed) _add(topic);
    }
  }

  void _disconnect() {
    _generation++;
    _isConnected = false;
    unawaited(_messages?.cancel());
    _messages = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) unawaited(socket.close().catchError((Object _) {}));
  }
}

/// Which branch this device listens to; owners can switch.
final liveBranchIdProvider = NotifierProvider<LiveBranchId, int?>(
  LiveBranchId.new,
);

class LiveBranchId extends Notifier<int?> {
  @override
  int? build() => ref.watch(sessionControllerProvider)?.branchId;

  void listenTo(int branchId) => state = branchId;
}

final liveUpdatesProvider = Provider<LiveUpdates>((ref) {
  final live = SocketLiveUpdates(
    uri: ApiConfig.realtimeUri(),
    hello: () async {
      final token = await ref.read(tokenStoreProvider).read();
      final branchId = ref.read(liveBranchIdProvider);
      return {'token': ?token, 'branch_id': ?branchId};
    },
  );
  ref
    ..listen(sessionControllerProvider, (_, _) => live.reconnect())
    ..listen(liveBranchIdProvider, (_, _) => live.reconnect())
    ..onDispose(live.dispose);
  return live;
});
