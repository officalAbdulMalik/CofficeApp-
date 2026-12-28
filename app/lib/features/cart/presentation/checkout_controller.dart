import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/idempotency_key.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../data/slot_repository.dart';
import '../domain/order_lines.dart';
import '../domain/pickup.dart';
import 'cart_controller.dart';

final pickupSlotsProvider = FutureProvider.autoDispose<List<PickupSlot>>((
  ref,
) async {
  final branchId = ref.watch(currentBranchIdProvider).value;
  if (branchId == null) return const [];
  return ref.watch(slotRepositoryProvider).fetchSlots(branchId);
});

final pickupChoiceProvider =
    NotifierProvider<PickupChoiceController, PickupChoice>(
      PickupChoiceController.new,
    );

/// When the customer wants this cart. Kept outside the cart screen, so the
/// time a guest picked is still there after they sign in at checkout. Back to
/// ASAP when the cart empties or the branch changes.
class PickupChoiceController extends Notifier<PickupChoice> {
  @override
  PickupChoice build() {
    var branchId = ref.read(currentBranchIdProvider).value;
    ref
      ..listen(currentBranchIdProvider.select((id) => id.value), (_, next) {
        // Null only means the branches are loading again.
        if (next == null) return;
        if (branchId != null && next != branchId) reset();
        branchId = next;
      })
      ..listen(cartControllerProvider.select((cart) => cart.isEmpty), (
        _,
        isEmpty,
      ) {
        if (isEmpty) reset();
      });
    return const PickupAsap();
  }

  void pick(PickupChoice choice) => state = choice;

  void reset() => state = const PickupAsap();
}

final checkoutControllerProvider = NotifierProvider<CheckoutController, bool>(
  CheckoutController.new,
);

/// Places the cart as an app order, paid at the counter on pickup. State is
/// true while sending.
class CheckoutController extends Notifier<bool> {
  final _key = IdempotencyKey();

  @override
  bool build() => false;

  /// Returns the new order, or null when there is nothing to place. Throws
  /// an `ApiException` when the café can't take it. [rewardId] is spent only
  /// when the cart uses a reward.
  Future<Order?> placeOrder(PickupChoice pickup, {int? rewardId}) async {
    final cart = ref.read(cartControllerProvider);
    final branch = ref.read(selectedBranchProvider);
    final session = ref.read(sessionControllerProvider);
    if (state || cart.isEmpty || branch == null || session == null) {
      return null;
    }
    final pickupAt = switch (pickup) {
      PickupAt(:final slot) => slot.start,
      PickupAsap() => null,
    };

    state = true;
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .placeOrder(
            OrderDraft(
              branchId: branch.id,
              branchName: branch.fullName,
              customerName: session.displayName,
              customerId: session.userId,
              channel: OrderChannel.app,
              pickupAt: pickupAt,
              rewardId: cart.hasReward ? rewardId : null,
              taxMinor: cart.taxMinor,
              lines: cart.toOrderLines(),
            ),
            idempotencyKey: _key.forOrder(
              '${session.userId}|${branch.id}|$pickupAt|${cart.signature}|$rewardId',
            ),
          );
      _key.clear();
      ref.read(cartControllerProvider.notifier).clear();
      return order;
    } finally {
      state = false;
    }
  }
}
