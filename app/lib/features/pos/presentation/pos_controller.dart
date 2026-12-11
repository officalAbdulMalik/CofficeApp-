import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/brand/brand_config.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../cart/domain/cart.dart';
import '../../menu/domain/menu_item.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../../rewards/data/loyalty_lookup_repository.dart';
import '../domain/pos_ticket.dart';

final posControllerProvider = NotifierProvider<PosController, PosTicket>(
  PosController.new,
);

/// Builds a counter order and sends it to the same bar queue as app orders.
class PosController extends Notifier<PosTicket> {
  @override
  PosTicket build() => PosTicket(
    cart: Cart(taxRateBp: ref.watch(brandConfigProvider).taxRateBp),
  );

  /// Tapping a tile adds it with the default size and milk.
  void addItem(MenuItem item) {
    if (item.isSoldOut) return;
    final line = CartLine.fromItem(
      item,
      choices: [for (final g in item.primaryGroups) g.defaultChoice],
    );
    state = state.copyWith(cart: state.cart.add(line));
  }

  void setQty(int index, int qty) =>
      state = state.copyWith(cart: state.cart.setQty(index, qty));

  void setTip(int percent) => state = state.copyWith(tipPercent: percent);

  Future<void> lookUp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    final member = await ref
        .read(loyaltyLookupRepositoryProvider)
        .findByPhone(digits);
    if (!ref.mounted) return;
    state = member == null
        ? state.copyWith(clearMember: true, isLookupMissed: true)
        : state.copyWith(member: member, isLookupMissed: false);
  }

  void clearMember() =>
      state = state.copyWith(clearMember: true, isLookupMissed: false);

  bool _isPaying = false;

  /// Sends the ticket to the bar and starts a fresh one. Returns the order.
  /// [walkInName] goes on the cup when no loyalty member is attached.
  Future<Order?> pay({
    required String paymentLabel,
    required String walkInName,
  }) async {
    final ticket = state;
    final branch = ref.read(selectedBranchProvider);
    if (_isPaying || ticket.cart.isEmpty || branch == null) return null;
    _isPaying = true;
    final Order order;
    try {
      order = await ref
          .read(orderRepositoryProvider)
          .placeOrder(
            OrderDraft(
              customerName: ticket.member?.name ?? walkInName,
              channel: OrderChannel.counter,
              branchName: '${branch.name} · ${branch.area}',
              taxMinor: ticket.cart.taxMinor,
              tipMinor: ticket.tipMinor,
              paymentLabel: paymentLabel,
              lines: [
                for (final line in ticket.cart.lines)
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
            idempotencyKey:
                '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}',
          );
    } finally {
      _isPaying = false;
    }
    if (ref.mounted) state = PosTicket(cart: ticket.cart.clear());
    return order;
  }
}
