import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/queue/presentation/queue_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('shows the three columns with tickets', (tester) async {
    await pumpScreen(
      tester,
      const QueueScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    expect(find.text(l10n.queueColumnNew), findsOneWidget);
    expect(find.text('Hamza'), findsOneWidget);
    expect(find.text('Bilal'), findsOneWidget);
  });

  testWidgets('Start moves a new ticket to making', (tester) async {
    final orders = SampleOrderRepository(clock: () => testNow);
    addTearDown(orders.dispose);
    await pumpScreen(
      tester,
      const QueueScreen(),
      session: nida,
      shell: AppShell.staff,
      orders: orders,
    );
    final hamzaCard = find.ancestor(
      of: find.text('Hamza'),
      matching: find.byType(BrewCard),
    );
    await tester.tap(
      find.descendant(of: hamzaCard, matching: find.text(l10n.queueStart)),
    );
    await tester.pump();
    await tester.pump();
    final hamza = (await orders.watchOrders().first).firstWhere(
      (o) => o.id == 216,
    );
    expect(hamza.status, OrderStatus.making);
  });

  group('ticket changes', () {
    late SampleOrderRepository orders;

    Future<Order> order(int id) => orders.fetchOrder(id);

    Future<void> pumpQueue(WidgetTester tester) async {
      orders = SampleOrderRepository(clock: () => testNow);
      addTearDown(orders.dispose);
      await pumpScreen(
        tester,
        const QueueScreen(),
        session: nida,
        shell: AppShell.staff,
        orders: orders,
      );
    }

    Finder onCard(String name, Finder what) => find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(BrewCard)),
      matching: what,
    );

    testWidgets('an unpaid order asks how it was paid at hand-over', (
      tester,
    ) async {
      await pumpQueue(tester);
      final unpaid = (await orders.watchOrders().first).firstWhere(
        (o) => o.status == OrderStatus.making && o.isPaymentDue,
      );
      await orders.setStatus(unpaid.id, OrderStatus.ready);
      await tester.pumpAndSettle();

      final handOver = onCard(
        unpaid.customerName,
        find.text(l10n.queuePickedUp),
      );
      await tester.ensureVisible(handOver);
      await tester.pumpAndSettle();
      await tester.tap(handOver);
      await tester.pumpAndSettle();
      expect((await order(unpaid.id)).status, OrderStatus.ready);
      await tester.tap(find.text(l10n.orderPaidCash));
      await tester.pumpAndSettle();

      final done = await order(unpaid.id);
      expect(done.status, OrderStatus.pickedUp);
      expect(done.paymentStatus, PaymentStatus.paid);
      expect(done.paymentMethod, PaymentMethod.cash);
    });

    testWidgets('cancelling needs a reason', (tester) async {
      await pumpQueue(tester);
      await tester.tap(onCard('Hamza', find.byTooltip(l10n.queueCancel)));
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(
        FilledButton,
        l10n.queueCancelConfirm,
      );
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'Out of milk');
      if (find.text(l10n.queueManagerPin).evaluate().isNotEmpty) {
        await tester.enterText(find.byType(TextField).last, '1111');
      }
      await tester.pump();
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      final hamza = await order(216);
      expect(hamza.status, OrderStatus.cancelled);
      expect(hamza.cancelReason, 'Out of milk');
    });

    testWidgets('a failed change says so and leaves the ticket', (
      tester,
    ) async {
      await pumpQueue(tester);
      orders.nextError = const NetworkException();
      await tester.tap(onCard('Hamza', find.text(l10n.queueStart)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(l10n.errorNetwork), findsOneWidget);
      expect((await order(216)).status, OrderStatus.received);
    });
  });

  testWidgets('clocking in checks the PIN', (tester) async {
    await pumpScreen(
      tester,
      const QueueScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    await tester.tap(find.byTooltip(l10n.clockOpen));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '9999');
    await tester.pump();
    await tester.tap(find.text(l10n.clockIn));
    await tester.pumpAndSettle();
    expect(find.text(l10n.clockPinError), findsOneWidget);

    await tester.enterText(find.byType(TextField), SampleShiftRepository.pin);
    await tester.pump();
    await tester.tap(find.text(l10n.clockIn));
    await tester.pumpAndSettle();
    expect(find.text(l10n.clockTitle), findsNothing);
  });
}
