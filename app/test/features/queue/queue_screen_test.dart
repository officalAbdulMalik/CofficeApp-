import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/queue/presentation/queue_screen.dart';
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
}
