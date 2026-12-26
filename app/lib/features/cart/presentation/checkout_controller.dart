import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/branch.dart';
import '../../account/data/account_repository.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../data/slot_repository.dart';
import '../domain/pickup.dart';
import 'cart_controller.dart';

final pickupSlotsProvider = FutureProvider.autoDispose<List<PickupSlot>>((ref) {
  final branchId = ref.watch(selectedBranchIdProvider);
  return ref
      .watch(slotRepositoryProvider)
      .fetchSlots(branchId: branchId, now: DateTime.now());
});

final checkoutControllerProvider =
    NotifierProvider.autoDispose<CheckoutController, bool>(
      CheckoutController.new,
    );

/// Places the cart as an app order. State is true while paying.
class CheckoutController extends Notifier<bool> {
  /// Kept across retries so a repeated tap never creates a second order
  /// (section 6.10); cleared once an order is placed.
  String? _idempotencyKey;

  static const busyDelay = Duration(minutes: 10);

  @override
  bool build() => false;

  /// Returns the new order, or null when nothing could be placed.
  Future<Order?> placeOrder(PickupChoice pickup) async {
    final cart = ref.read(cartControllerProvider);
    final branch = ref.read(selectedBranchProvider);
    final session = ref.read(sessionControllerProvider);
    if (state || cart.isEmpty || branch == null || session == null) {
      return null;
    }
    if (branch.orderingMode == AppOrderingMode.off) return null;

    state = true;
    try {
      final profile = await ref.read(accountRepositoryProvider).fetchProfile();
      final key = _idempotencyKey ??= _newKey();
      final order = await ref
          .read(orderRepositoryProvider)
          .placeOrder(
            OrderDraft(
              customerName: session.displayName,
              customerId: session.userId,
              channel: OrderChannel.app,
              branchName: '${branch.name} · ${branch.area}',
              taxMinor: cart.taxMinor,
              pickupAt: _pickupAt(pickup, branch),
              paymentLabel: profile.paymentLabel,
              lines: [
                for (final line in cart.lines)
                  OrderLine(
                    itemId: line.itemId,
                    name: line.itemName,
                    choiceNames: [for (final c in line.choices) c.name],
                    qty: line.qty,
                    unitPriceMinor: line.unitPriceMinor,
                    isDrink: line.isDrink,
                  ),
              ],
            ),
            idempotencyKey: key,
          );
      _idempotencyKey = null;
      ref.read(cartControllerProvider.notifier).clear();
      return order;
    } finally {
      if (ref.mounted) state = false;
    }
  }

  static DateTime _pickupAt(PickupChoice pickup, Branch branch) {
    final base = switch (pickup) {
      PickupAt(:final slot) => slot.start,
      PickupAsap() => DateTime.now().add(Duration(minutes: branch.waitMinutes)),
    };
    return branch.orderingMode == AppOrderingMode.busy
        ? base.add(busyDelay)
        : base;
  }

  static String _newKey() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
}
