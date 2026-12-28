import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/pos/presentation/pos_controller.dart';
import 'package:brewline_app/features/pos/presentation/pos_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('starts empty and adds a tapped item', (tester) async {
    await pumpScreen(
      tester,
      const PosScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    expect(find.text(l10n.posEmptyTitle), findsOneWidget);
    await tester.tap(find.text('Flat White').first);
    await tester.pump();
    expect(find.text(l10n.posEmptyTitle), findsNothing);
  });

  testWidgets('paying sends a counter order to the bar', (tester) async {
    final orders = SampleOrderRepository(clock: () => testNow, seed: const []);
    addTearDown(orders.dispose);
    await pumpScreen(
      tester,
      const PosScreen(),
      session: nida,
      shell: AppShell.staff,
      orders: orders,
    );
    await tester.tap(find.text('Flat White').first);
    await tester.pump();
    await tester.tap(find.text(l10n.posPayCash));
    await tester.pumpAndSettle();
    final placed = await orders.watchOrders().first;
    expect(placed.single.channel, OrderChannel.counter);
    expect(find.text(l10n.posEmptyTitle), findsOneWidget);
  });

  testWidgets('a line can be changed to a large', (tester) async {
    final container = await pumpScreen(
      tester,
      const PosScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    await tester.tap(find.text('Flat White').first);
    await tester.pump();
    final before = container.read(posControllerProvider).cart.totalMinor;
    await tester.tap(find.text('1× Flat White'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.pump();
    await tester.tap(find.text(l10n.posLineSave));
    await tester.pumpAndSettle();
    expect(
      container.read(posControllerProvider).cart.totalMinor,
      greaterThan(before),
    );
  });

  testWidgets('a table order keeps its name and table after a lost reply', (
    tester,
  ) async {
    final orders = SampleOrderRepository(clock: () => testNow, seed: const [])
      ..nextError = const NetworkException();
    addTearDown(orders.dispose);
    final container = await pumpScreen(
      tester,
      const PosScreen(),
      session: nida,
      shell: AppShell.staff,
      orders: orders,
    );
    await tester.tap(find.text('Flat White').first);
    container
        .read(posControllerProvider.notifier)
        .setDetails(name: 'Omar', table: '4');
    await tester.pump();

    await tester.tap(find.text(l10n.posPayCash));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.posFailed(l10n.errorNetwork)), findsOneWidget);
    expect(container.read(posControllerProvider).cart.isEmpty, isFalse);

    await tester.tap(find.text(l10n.posPayCash));
    await tester.pumpAndSettle();
    expect(orders.keys.toSet(), hasLength(1));
    final placed = (await orders.watchOrders().first).single;
    expect(placed.channel, OrderChannel.table);
    expect(placed.tableLabel, '4');
    expect(placed.customerName, 'Omar');
  });

  testWidgets('a finished sale leaves no phone number behind', (tester) async {
    await pumpScreen(
      tester,
      const PosScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    await tester.enterText(find.byType(TextField).last, '03001234567');
    await tester.tap(find.byTooltip(l10n.posLoyaltyFind));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sara K.'), findsWidgets);
    await tester.tap(find.text('Flat White').first);
    await tester.pump();
    await tester.tap(find.text(l10n.posPayCash));
    await tester.pumpAndSettle();
    expect(find.text('03001234567'), findsNothing);
    expect(find.text(l10n.posLoyaltyHint), findsOneWidget);
  });
}
