import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/pos/presentation/pos_screen.dart';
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
}
