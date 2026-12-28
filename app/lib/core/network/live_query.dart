import 'dart:async';

import 'live_updates.dart';

/// Fetches now, then again whenever one of [topics] changes. While the
/// socket is down it refreshes at most every [pollEvery].
///
/// A failed refresh keeps the last good data on screen; only a failure with
/// nothing to show is reported.
Stream<T> liveQuery<T>(
  LiveUpdates live, {
  required Set<LiveTopic> topics,
  required Future<T> Function() fetch,
  Duration pollEvery = const Duration(seconds: 5),
}) {
  final query = _LiveQuery(live, topics, fetch, pollEvery);
  return query.stream;
}

final class _LiveQuery<T> {
  _LiveQuery(this._live, this._topics, this._fetch, this._pollEvery);

  final LiveUpdates _live;
  final Set<LiveTopic> _topics;
  final Future<T> Function() _fetch;
  final Duration _pollEvery;

  late final _controller = StreamController<T>(
    onListen: _start,
    onResume: _onResume,
    onCancel: () => _ticks?.cancel(),
  );
  StreamSubscription<LiveTopic?>? _ticks;
  final _sinceFetch = Stopwatch();
  bool _hasData = false;
  bool _isFetching = false;
  bool _isStale = false;

  Stream<T> get stream => _controller.stream;

  void _start() {
    _ticks = _live.ticks.listen((topic) {
      // Timers drift a little; half a second early still counts as due.
      final isDue =
          _sinceFetch.elapsed >= _pollEvery - const Duration(milliseconds: 500);
      if (topic == null ? isDue || !_hasData : _topics.contains(topic)) {
        unawaited(_refresh());
      }
    });
    unawaited(_refresh());
  }

  void _onResume() {
    if (_isStale) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    // Nobody is looking, or a fetch is running: catch up afterwards.
    if (_isFetching || _controller.isPaused) {
      _isStale = true;
      return;
    }
    _isFetching = true;
    _isStale = false;
    _sinceFetch
      ..reset()
      ..start();
    try {
      final data = await _fetch();
      _hasData = true;
      if (!_controller.isClosed) _controller.add(data);
    } on Object catch (error, stack) {
      if (!_hasData && !_controller.isClosed) {
        _controller.addError(error, stack);
      }
    }
    _isFetching = false;
    if (_isStale && _controller.hasListener) unawaited(_refresh());
  }
}
