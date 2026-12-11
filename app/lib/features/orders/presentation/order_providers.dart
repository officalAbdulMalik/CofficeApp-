import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../data/order_repository.dart';
import '../domain/order.dart';

/// Every order in the branch queue, newest first.
final allOrdersProvider = StreamProvider<List<Order>>(
  (ref) => ref.watch(orderRepositoryProvider).watchOrders(),
);

/// The signed-in customer's orders; empty for guests.
final myOrdersProvider = Provider<AsyncValue<List<Order>>>((ref) {
  final userId = ref.watch(sessionControllerProvider)?.userId;
  return ref
      .watch(allOrdersProvider)
      .whenData(
        (orders) => userId == null
            ? const <Order>[]
            : orders.where((o) => o.customerId == userId).toList(),
      );
});

/// One order by id, live; null when it doesn't exist.
final orderByIdProvider = Provider.family<AsyncValue<Order?>, int>(
  (ref, id) => ref
      .watch(allOrdersProvider)
      .whenData((orders) => orders.where((o) => o.id == id).firstOrNull),
);

/// The customer's most recent picked-up order, for "Your usual".
///
/// Reads [allOrdersProvider] directly rather than [myOrdersProvider]: Home
/// keeps this alive while the Orders tab is hidden, and a hidden dependent
/// of a provider that the Orders tab resumes mid-build makes Riverpod
/// schedule a rebuild during build.
final usualOrderProvider = Provider<Order?>((ref) {
  final userId = ref.watch(sessionControllerProvider)?.userId;
  if (userId == null) return null;
  final orders = ref.watch(allOrdersProvider).value ?? const [];
  return orders
      .where((o) => o.customerId == userId)
      .where((o) => o.status == OrderStatus.pickedUp)
      .firstOrNull;
});
