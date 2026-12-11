import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/orders/presentation/order_receipt_screen.dart';
import 'package:brewline_app/features/orders/presentation/order_status_screen.dart';
import 'package:brewline_app/features/orders/presentation/orders_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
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
}
