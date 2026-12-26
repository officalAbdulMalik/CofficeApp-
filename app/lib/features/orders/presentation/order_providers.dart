import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permission.dart';
import '../../../core/auth/session_controller.dart';
import '../../branches/presentation/branch_providers.dart';
import '../data/order_repository.dart';
import '../domain/order.dart';

/// Live orders: the branch queue for staff, their own for customers, none
/// for guests.
final allOrdersProvider = StreamProvider<List<Order>>((ref) {
  final (userId, isStaff) = ref.watch(
    sessionControllerProvider.select(
      (s) => (s?.userId, s?.can(Permission.useStaffQueue) ?? false),
    ),
  );
  if (userId == null) return Stream.value(const []);
  final repository = ref.watch(orderRepositoryProvider);
  if (!isStaff) return repository.watchOrders(const MyOrders());
  return switch (ref.watch(currentBranchIdProvider)) {
    AsyncData(:final value) => repository.watchOrders(BranchQueue(value)),
    AsyncError(:final error, :final stackTrace) => Stream.error(
      error,
      stackTrace,
    ),
    // Stays loading until the branch is known, then this provider rebuilds.
    _ => Stream.fromFuture(Completer<List<Order>>().future),
  };
});

/// The signed-in customer's newest orders; empty for guests.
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

/// An order that isn't among the live ones, such as an old receipt.
final _fetchedOrderProvider = FutureProvider.autoDispose.family<Order, int>(
  (ref, id) => ref.watch(orderRepositoryProvider).fetchOrder(id),
);

/// One order by id, live while it is recent. Errors with `NotFoundException`
/// when it doesn't exist.
final orderByIdProvider = Provider.autoDispose.family<AsyncValue<Order>, int>((
  ref,
  id,
) {
  final live = ref.watch(allOrdersProvider);
  final match = live.value?.where((o) => o.id == id).firstOrNull;
  if (match != null) return AsyncData(match);
  if (live is AsyncLoading) return const AsyncLoading();
  return ref.watch(_fetchedOrderProvider(id));
});

/// "Try again" on one order.
void reloadOrder(WidgetRef ref, int id) => ref
  ..invalidate(allOrdersProvider)
  ..invalidate(_fetchedOrderProvider(id));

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

/// Orders older than the live page, loaded as the customer asks for them.
final class OlderOrders {
  const OlderOrders({
    this.orders = const [],
    this.nextPage = 2,
    this.hasMore = true,
    this.isLoading = false,
  });

  final List<Order> orders;
  final int nextPage;
  final bool hasMore;
  final bool isLoading;
}

final olderOrdersProvider =
    NotifierProvider.autoDispose<OlderOrdersController, OlderOrders>(
      OlderOrdersController.new,
    );

class OlderOrdersController extends Notifier<OlderOrders> {
  @override
  OlderOrders build() {
    ref.watch(sessionControllerProvider);
    return const OlderOrders();
  }

  Future<void> loadMore() async {
    final before = state;
    if (before.isLoading || !before.hasMore) return;
    state = OlderOrders(
      orders: before.orders,
      nextPage: before.nextPage,
      isLoading: true,
    );
    try {
      final page = await ref
          .read(orderRepositoryProvider)
          .fetchHistory(before.nextPage);
      if (!ref.mounted) return;
      state = OlderOrders(
        orders: [...before.orders, ...page.orders],
        nextPage: before.nextPage + 1,
        hasMore: page.hasMore,
      );
    } on Object {
      if (ref.mounted) state = before;
      rethrow;
    }
  }
}
