import 'package:brewline_app/features/home/presentation/widgets/usual_card.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/orders/presentation/order_providers.dart';
import 'package:brewline_app/features/orders/presentation/order_receipt_screen.dart';
import 'package:brewline_app/features/orders/presentation/order_status_screen.dart';
import 'package:brewline_app/features/orders/presentation/orders_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
import '../../helpers/pump_brew.dart';
import '../../helpers/pump_screen.dart';

void main() {
  group('orders list', () {
    testWidgets('shows the active order first', (tester) async {
      await pumpScreen(tester, const OrdersScreen());
      await tester.tap(find.text(l10n.ordersActiveTab(1)));
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.orderStatusMaking), findsOneWidget);
    });

    testWidgets('past tab lists history with reorder', (tester) async {
      await pumpScreen(tester, const OrdersScreen());
      await tester.tap(find.text(l10n.ordersPastTab));
      await tester.pumpAndSettle();
      expect(find.text(l10n.ordersReorder), findsWidgets);
    });

    testWidgets('guests are asked to sign in', (tester) async {
      await pumpScreen(tester, const OrdersScreen(), session: null);
      expect(find.text(l10n.ordersGuestTitle), findsOneWidget);
    });
  });

  group('live status', () {
    testWidgets('follows the bar from making to ready', (tester) async {
      final orders = SampleOrderRepository(clock: () => testNow);
      addTearDown(orders.dispose);
      await pumpScreen(
        tester,
        const OrderStatusScreen(orderId: 214),
        orders: orders,
      );
      expect(find.text(l10n.orderMakingTitle), findsOneWidget);

      await orders.setStatus(214, OrderStatus.ready);
      await tester.pump();
      await tester.pump();
      expect(find.text(l10n.orderReadyTitle), findsOneWidget);
    });

    testWidgets('an unknown order says so', (tester) async {
      await pumpScreen(tester, const OrderStatusScreen(orderId: 1));
      expect(find.text(l10n.orderNotFound), findsOneWidget);
    });
  });

  testWidgets('receipt shows the totals and reorder', (tester) async {
    await pumpScreen(tester, const OrderReceiptScreen(orderId: 209));
    expect(find.text(l10n.orderTitle('A-209')), findsOneWidget);
    expect(find.text(l10n.orderAgain), findsOneWidget);
  });

  testWidgets('receipt says when it was picked up, not the planned time', (
    tester,
  ) async {
    final order = _order(
      OrderStatus.pickedUp,
      pickupAt: DateTime(2026, 1, 5, 18, 27),
      statusChangedAt: DateTime(2026, 1, 5, 18, 4),
    );
    await _pumpWith(tester, const OrderReceiptScreen(orderId: 1), order);
    expect(find.textContaining('6:04'), findsOneWidget);
    expect(find.textContaining('6:27'), findsNothing);
  });

  testWidgets('a ready order is not called in progress', (tester) async {
    await _pumpWith(
      tester,
      const OrderReceiptScreen(orderId: 1),
      _order(OrderStatus.ready),
    );
    expect(find.text(l10n.orderReadyTitle), findsOneWidget);
    expect(find.text(l10n.orderInProgress), findsNothing);
  });

  testWidgets('once picked up every step is done', (tester) async {
    await _pumpWith(
      tester,
      const OrderStatusScreen(orderId: 1),
      _order(OrderStatus.pickedUp),
    );
    expect(
      find.bySemanticsLabel(l10n.commonStepDone(l10n.orderStepReady)),
      findsOneWidget,
    );
    expect(find.text(l10n.orderPickedUpBodyNoStamps), findsOneWidget);
  });

  testWidgets('the usual shows its price without the free drink', (
    tester,
  ) async {
    await pumpBrew(
      tester,
      ProviderScope(
        overrides: appOverrides(session: sara),
        child: UsualCard(order: _order(OrderStatus.pickedUp)),
      ),
    );
    expect(find.textContaining('4.80'), findsOneWidget);
  });
}

/// One latte for 480, of which a reward paid 400.
Order _order(
  OrderStatus status, {
  DateTime? pickupAt,
  DateTime? statusChangedAt,
}) => Order(
  id: 1,
  code: 'A-1',
  customerName: 'Sara',
  channel: OrderChannel.app,
  status: status,
  branchName: 'Saddar',
  placedAt: testNow,
  pickupAt: pickupAt ?? testNow,
  statusChangedAt: statusChangedAt,
  hasUsedReward: true,
  discountMinor: 400,
  stampsEarned: 0,
  taxMinor: 0,
  lines: const [OrderLine(name: 'Latte', unitPriceMinor: 480)],
);

Future<void> _pumpWith(WidgetTester tester, Widget screen, Order order) =>
    pumpBrew(
      tester,
      ProviderScope(
        overrides: [
          ...appOverrides(session: sara),
          orderByIdProvider(order.id).overrideWithValue(AsyncData(order)),
        ],
        child: screen,
      ),
      wrapInScaffold: false,
    );
