import 'dart:async';

import 'package:brewline_app/core/network/live_updates.dart';

/// Ticks only when a test says so.
final class FakeLiveUpdates implements LiveUpdates {
  final _ticks = StreamController<LiveTopic?>.broadcast(sync: true);

  @override
  Stream<LiveTopic?> get ticks => _ticks.stream;

  /// What the timer sends while the socket is down.
  void poll() => _ticks.add(null);

  @override
  void nudge(LiveTopic topic) => _ticks.add(topic);

  @override
  void reconnect() {}
}
