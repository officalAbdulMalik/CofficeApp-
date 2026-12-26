import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/brand/brand_config.dart';
import '../../../core/network/idempotency_key.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../cart/domain/cart.dart';
import '../../cart/domain/order_lines.dart';
import '../../menu/domain/menu_item.dart';
import '../../menu/presentation/menu_providers.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../../rewards/data/loyalty_lookup_repository.dart';
import '../domain/pos_ticket.dart';

final posControllerProvider = NotifierProvider<PosController, PosTicket>(
  PosController.new,
);

/// Builds a counter order and sends it to the same bar queue as app orders.
class PosController extends Notifier<PosTicket> {
  final _key = IdempotencyKey();
  bool _isPaying = false;

  @override
  PosTicket build() {
    // A new person at the tablet starts with a clean ticket.
    ref.watch(sessionControllerProvider.select((s) => s?.userId));
    final fallback = ref.watch(brandConfigProvider).taxRateBp;
    ref.listen(menuProvider.select((menu) => menu.value?.taxRateBp), (_, bp) {
      if (bp != null) state = state.copyWith(cart: state.cart.withTaxRate(bp));
    });
    return PosTicket(
      cart: Cart(
        taxRateBp: ref.read(menuProvider).value?.taxRateBp ?? fallback,
      ),
    );
  }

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

  void replaceLine(int index, CartLine line) =>
      state = state.copyWith(cart: state.cart.replaceAt(index, line));

  void setTip(int percent) => state = state.copyWith(tipPercent: percent);

  void setDetails({required String name, required String table}) => state =
      state.copyWith(customerName: name.trim(), tableLabel: table.trim());

  void setReward({required bool isUsed}) =>
      state = state.copyWith(cart: state.cart.withReward(isUsed: isUsed));

  void clear() => state = PosTicket(cart: state.cart.clear());

  /// Throws an `ApiException` when the lookup itself failed.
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

  void clearMember() => state = state.copyWith(
    clearMember: true,
    isLookupMissed: false,
    cart: state.cart.withReward(isUsed: false),
  );

  /// Sends the ticket to the bar and starts a fresh one. Returns the order,
  /// or null when there is nothing to send. On an `ApiException` the ticket
  /// stays, and paying again never sends it twice.
  Future<Order?> pay(
    PaymentMethod payment, {
    required String walkInName,
  }) async {
    final ticket = state;
    final branch = ref.read(selectedBranchProvider);
    if (_isPaying || ticket.cart.isEmpty || branch == null) return null;
    _isPaying = true;
    final member = ticket.member;
    final name = ticket.customerName.isEmpty
        ? member?.name ?? walkInName
        : ticket.customerName;
    final table = ticket.tableLabel;
    final reward = ticket.cart.hasReward ? member?.rewards.firstOrNull : null;
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .placeOrder(
            OrderDraft(
              branchId: branch.id,
              branchName: branch.fullName,
              customerName: name,
              customerId: member?.id,
              channel: table.isEmpty
                  ? OrderChannel.counter
                  : OrderChannel.table,
              tableLabel: table.isEmpty ? null : table,
              taxMinor: ticket.cart.taxMinor,
              tipPercent: ticket.tipPercent,
              paymentMethod: payment,
              rewardId: reward?.id,
              lines: ticket.cart.toOrderLines(),
            ),
            // The method isn't part of it: after a lost reply the first
            // payment counts, whatever is tapped next.
            idempotencyKey: _key.forOrder(
              [
                branch.id,
                name,
                table,
                member?.id,
                reward?.id,
                ticket.tipPercent,
                ticket.cart.signature,
              ].join('|'),
            ),
          );
      _key.clear();
      if (ref.mounted) clear();
      return order;
    } finally {
      _isPaying = false;
    }
  }
}
