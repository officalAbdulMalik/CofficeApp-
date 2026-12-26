import 'package:brewline_app/features/notifications/presentation/inbox_screen.dart';
import 'package:brewline_app/features/notifications/presentation/notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('lists messages, marks them read, keeps the new dot', (
    tester,
  ) async {
    final container = await pumpScreen(tester, const InboxScreen());
    await tester.pumpAndSettle();
    expect(find.text('Order A-214 is ready'), findsOneWidget);
    expect(find.text('You have a free drink'), findsOneWidget);
    expect(container.read(unreadCountProvider), 0);
    final dots = tester
        .widgetList<Badge>(find.byType(Badge))
        .where((badge) => badge.isLabelVisible);
    expect(dots, hasLength(1));
  });
}
