import 'dart:async';

import 'package:brewline_app/core/network/live_query.dart';
import 'package:brewline_app/core/network/live_updates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_live_updates.dart';

void main() {
  late FakeLiveUpdates live;
  late int fetches;
  Object? failure;

  setUp(() {
    live = FakeLiveUpdates();
    fetches = 0;
    failure = null;
  });

  Stream<int> query() => liveQuery(
    live,
    topics: const {LiveTopic.orders},
    fetch: () async {
      fetches++;
      if (failure case final error?) throw error;
      return fetches;
    },
  );

  test('fetches at once, then only for its own topics', () async {
    final values = <int>[];
    final sub = query().listen(values.add);
    await pumpEventQueue();
    live.nudge(LiveTopic.menu);
    await pumpEventQueue();
    expect(values, [1]);
    live.nudge(LiveTopic.orders);
    await pumpEventQueue();
    expect(values, [1, 2]);
    await sub.cancel();
  });

  test('a timer tick right after a fetch is skipped', () async {
    final sub = query().listen((_) {});
    await pumpEventQueue();
    live.poll();
    await pumpEventQueue();
    expect(fetches, 1);
    await sub.cancel();
  });

  test('a failed refresh keeps the data; a first failure is told', () async {
    final errors = <Object>[];
    final values = <int>[];
    final sub = query().listen(values.add, onError: errors.add);
    await pumpEventQueue();
    failure = StateError('offline');
    live.nudge(LiveTopic.orders);
    await pumpEventQueue();
    expect(values, [1]);
    expect(errors, isEmpty);
    await sub.cancel();

    final second = query().listen(values.add, onError: errors.add);
    await pumpEventQueue();
    expect(errors, hasLength(1));
    // The next tick tries again and recovers.
    failure = null;
    live.poll();
    await pumpEventQueue();
    expect(values, hasLength(2));
    await second.cancel();
  });

  test('a change during a fetch is fetched afterwards', () async {
    final gate = Completer<void>();
    var calls = 0;
    final sub = liveQuery(
      live,
      topics: const {LiveTopic.orders},
      fetch: () async {
        calls++;
        if (calls == 1) await gate.future;
        return calls;
      },
    ).listen((_) {});
    live
      ..nudge(LiveTopic.orders)
      ..nudge(LiveTopic.orders);
    gate.complete();
    await pumpEventQueue();
    expect(calls, 2);
    await sub.cancel();
  });
}
