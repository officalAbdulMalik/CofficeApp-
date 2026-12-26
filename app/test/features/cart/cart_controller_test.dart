import 'package:brewline_app/features/cart/presentation/cart_controller.dart';
import 'package:brewline_app/features/menu/data/sample_menu.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';

void main() {
  Order orderOf(List<OrderLine> lines) => Order(
    id: 1,
    code: 'A-001',
    customerName: 'Sara',
    channel: OrderChannel.app,
    status: OrderStatus.pickedUp,
    branchName: 'Ember · Saddar',
    placedAt: testNow,
    pickupAt: testNow,
    lines: lines,
    taxMinor: 0,
  );

  test('reorder keeps the same choices and quantities', () {
    final container = appContainer();
    addTearDown(container.dispose);
    final added = container
        .read(cartControllerProvider.notifier)
        .reorder(
          orderOf(const [
            OrderLine(
              itemId: 1,
              name: 'Spanish Latte',
              choiceNames: ['Large', 'Oat', 'Extra shot'],
              qty: 2,
              unitPriceMinor: 0,
            ),
          ]),
          SampleMenu.menu,
        );
    final cart = container.read(cartControllerProvider);
    expect(added, 1);
    expect(cart.lines.single.qty, 2);
    expect(cart.lines.single.choices.map((c) => c.name), [
      'Large',
      'Oat',
      'Extra shot',
    ]);
    expect(cart.lines.single.unitPriceMinor, 480 + 60 + 60 + 80);
  });

  test('reorder skips sold-out and unknown items', () {
    final container = appContainer();
    addTearDown(container.dispose);
    final added = container
        .read(cartControllerProvider.notifier)
        .reorder(
          orderOf(const [
            OrderLine(itemId: 6, name: 'Almond Latte', unitPriceMinor: 500),
            OrderLine(name: 'Retired drink', unitPriceMinor: 300),
          ]),
          SampleMenu.menu,
        );
    expect(added, 0);
    expect(container.read(cartControllerProvider).isEmpty, isTrue);
  });

  test('missing choices fall back to the defaults', () {
    final container = appContainer();
    addTearDown(container.dispose);
    container
        .read(cartControllerProvider.notifier)
        .reorder(
          orderOf(const [
            OrderLine(itemId: 2, name: 'Flat White', unitPriceMinor: 440),
          ]),
          SampleMenu.menu,
        );
    expect(
      container
          .read(cartControllerProvider)
          .lines
          .single
          .choices
          .map((c) => c.name),
      ['Medium', 'Whole'],
    );
  });
}
