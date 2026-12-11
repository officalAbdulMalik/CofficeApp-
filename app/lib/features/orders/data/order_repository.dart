import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/order.dart';
import 'sample_order_repository.dart';

/// One order queue for every channel (section 6.1). Customers read their own
/// orders from it; the bar tablet reads the branch queue.
abstract interface class OrderRepository {
  /// Emits every order at once, then again after each change.
  Stream<List<Order>> watchOrders();

  /// Duplicate [idempotencyKey]s return the original order (section 6.10).
  Future<Order> placeOrder(OrderDraft draft, {required String idempotencyKey});

  /// Staff status change. `ready` assigns a free shelf code.
  Future<void> setStatus(int orderId, OrderStatus status);

  /// "I'm running late": pushes pickup back and tells the bar.
  Future<void> delayPickup(int orderId, Duration by);
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final repository = SampleOrderRepository(simulateBarista: true);
  ref.onDispose(repository.dispose);
  return repository;
});
