import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/live_updates.dart';
import '../domain/order.dart';
import 'api_order_repository.dart';

/// Whose orders to follow.
sealed class OrderScope {
  const OrderScope();
}

/// The signed-in customer's own orders, newest first.
final class MyOrders extends OrderScope {
  const MyOrders();
}

/// Every open ticket at the tablet's branch.
final class BranchQueue extends OrderScope {
  const BranchQueue(this.branchId);

  final int branchId;
}

typedef OrderPage = ({List<Order> orders, bool hasMore});

/// One order queue for every channel (section 6.1).
abstract interface class OrderRepository {
  /// Emits the current orders at once, then again after each change. For a
  /// customer that is the newest page; [fetchHistory] has the rest.
  Stream<List<Order>> watchOrders(OrderScope scope);

  /// The customer's orders, newest first; [page] starts at 1.
  Future<OrderPage> fetchHistory(int page);

  Future<Order> fetchOrder(int orderId);

  /// Duplicate [idempotencyKey]s return the original order (section 6.10).
  Future<Order> placeOrder(OrderDraft draft, {required String idempotencyKey});

  /// Staff status change. `ready` assigns a free shelf code; `pickedUp` needs
  /// a [payment] when nothing was paid yet.
  Future<void> setStatus(
    int orderId,
    OrderStatus status, {
    PaymentMethod? payment,
  });

  /// Cancels a ticket. Refunding a paid one needs a [managerPin] unless a
  /// manager is signed in.
  Future<void> cancelOrder(
    int orderId, {
    required String reason,
    String? managerPin,
  });

  /// "I'm running late": holds the order 10 more minutes and tells the bar.
  Future<Order> delayPickup(int orderId);
}

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => ApiOrderRepository(
    ref.watch(apiClientProvider),
    ref.watch(liveUpdatesProvider),
  ),
);
