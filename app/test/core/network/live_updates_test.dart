import 'dart:async';
import 'dart:convert';

import 'package:brewline_app/core/network/live_socket.dart';
import 'package:brewline_app/core/network/live_updates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('says hello, passes on changes, polls after a drop', (
    tester,
  ) async {
    final server = StreamController<Object?>();
    final sent = <String>[];
    var connects = 0;
    final live = SocketLiveUpdates(
      uri: Uri.parse('ws://example.test'),
      hello: () async => {'branch_id': 1},
      connect: (_) async {
        connects++;
        if (connects > 1) return null;
        return LiveSocket(
          messages: server.stream,
          send: sent.add,
          close: () async {},
        );
      },
    );
    final ticks = <LiveTopic?>[];
    final sub = live.ticks.listen(ticks.add);
    await tester.pump();
    expect(jsonDecode(sent.single), {'branch_id': 1});

    server.add('{"changed":"connected"}');
    await tester.pump();
    expect(ticks, [null]);
    ticks.clear();

    server
      ..add('{"changed":"orders"}')
      ..add('not json')
      ..add('{"changed":"something new"}');
    await tester.pump();
    expect(ticks, [LiveTopic.orders]);

    // Connected: no 5-second polling.
    ticks.clear();
    await tester.pump(const Duration(seconds: 10));
    expect(ticks, isEmpty);

    // Dropped: poll, and try the socket again.
    unawaited(server.close());
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(ticks, [null, null]);
    await tester.pump(const Duration(seconds: 5));
    expect(connects, greaterThan(1));

    unawaited(sub.cancel());
    live.dispose();
  });
}
