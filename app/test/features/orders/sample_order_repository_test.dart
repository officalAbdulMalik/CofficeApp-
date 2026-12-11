import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';

void main() {
  const draft = OrderDraft(
    customerName: 'Sara',
    customerId: 1,
    channel: OrderChannel.app,
    branchName: 'Ember · Saddar',
    taxMinor: 0,
    lines: [OrderLine(name: 'Mocha', unitPriceMinor: 490)],
  );

  test('a repeated idempotency key returns the first order', () async {
    final repo = SampleOrderRepository(clock: () => testNow, seed: const []);
    addTearDown(repo.dispose);
    final first = await repo.placeOrder(draft, idempotencyKey: 'k1');
    final again = await repo.placeOrder(draft, idempotencyKey: 'k1');
    final other = await repo.placeOrder(draft, idempotencyKey: 'k2');
    expect(again.id, first.id);
    expect(other.id, isNot(first.id));
    expect(first.status, OrderStatus.received);
    expect(first.code, startsWith('A-'));
  });

  test('ready assigns the first free shelf', () async {
    final repo = SampleOrderRepository(clock: () => testNow);
    addTearDown(repo.dispose);
    final order = await repo.placeOrder(draft, idempotencyKey: 'k');
    await repo.setStatus(order.id, OrderStatus.ready);
    final orders = await repo.watchOrders().first;
    final ready = orders.firstWhere((o) => o.id == order.id);
    // B11 and B12 are taken by the seeded queue.
    expect(ready.shelfCode, 'B13');
  });

  test('running late moves pickup back', () async {
    final repo = SampleOrderRepository(clock: () => testNow, seed: const []);
    addTearDown(repo.dispose);
    final order = await repo.placeOrder(draft, idempotencyKey: 'k');
    await repo.delayPickup(order.id, const Duration(minutes: 10));
    final orders = await repo.watchOrders().first;
    expect(
      orders.single.pickupAt,
      order.pickupAt.add(const Duration(minutes: 10)),
    );
  });

  test('the simulated barista moves app orders to ready', () async {
    final repo = SampleOrderRepository(
      clock: () => testNow,
      seed: const [],
      simulateBarista: true,
      makingAfter: const Duration(milliseconds: 5),
      readyAfter: const Duration(milliseconds: 10),
    );
    addTearDown(repo.dispose);
    final order = await repo.placeOrder(draft, idempotencyKey: 'k');
    final statuses = <OrderStatus>[];
    final sub = repo.watchOrders().listen((o) => statuses.add(o.single.status));
    addTearDown(sub.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(statuses.last, OrderStatus.ready);
    expect(statuses, contains(OrderStatus.making));
    expect(order.status, OrderStatus.received);
  });

  test('seeded data has an active order for Sara', () async {
    final repo = SampleOrderRepository(clock: () => testNow);
    addTearDown(repo.dispose);
    final orders = await repo.watchOrders().first;
    final mine = orders.where((o) => o.customerId == sara.userId);
    expect(mine.where((o) => o.isActive), hasLength(1));
    expect(mine.where((o) => !o.isActive), isNotEmpty);
  });
}
