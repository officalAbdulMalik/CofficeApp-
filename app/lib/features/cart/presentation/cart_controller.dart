import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/brand/brand_config.dart';
import '../../menu/domain/menu_item.dart';
import '../../menu/presentation/menu_providers.dart';
import '../../orders/domain/order.dart';
import '../domain/cart.dart';

final cartControllerProvider = NotifierProvider<CartController, Cart>(
  CartController.new,
);

class CartController extends Notifier<Cart> {
  @override
  Cart build() {
    final fallback = ref.watch(brandConfigProvider).taxRateBp;
    // Listening rather than watching keeps the lines when the menu refreshes.
    ref.listen(menuProvider.select((menu) => menu.value?.taxRateBp), (_, bp) {
      if (bp != null && bp != state.taxRateBp) state = state.withTaxRate(bp);
    });
    return Cart(taxRateBp: ref.read(menuProvider).value?.taxRateBp ?? fallback);
  }

  void add(CartLine line) => state = state.add(line);

  void removeAt(int index) => state = state.removeAt(index);

  void setQty(int index, int qty) => state = state.setQty(index, qty);

  void setReward({required bool isUsed}) =>
      state = state.withReward(isUsed: isUsed);

  void clear() => state = state.clear();

  /// "Order again": adds every line still on the menu and not sold out, with
  /// the same choices where they still exist. Returns how many were added.
  int reorder(Order order, Menu menu) {
    var added = 0;
    var next = state;
    for (final line in order.lines) {
      final id = line.itemId;
      final item = id == null ? null : menu.itemById(id);
      if (item == null || item.isSoldOut) continue;
      next = next.add(
        CartLine.fromItem(
          item,
          choices: _choicesFor(item, line),
          qty: line.qty,
        ),
      );
      added++;
    }
    state = next;
    return added;
  }

  static List<OptionChoice> _choicesFor(MenuItem item, OrderLine line) {
    bool wasPicked(OptionChoice c) =>
        line.choiceIds.contains(c.id) || line.choiceNames.contains(c.name);
    final picked = <OptionChoice>[];
    for (final group in item.groups) {
      final matches = group.choices.where(wasPicked);
      if (group.isPrimary) {
        picked.add(matches.isEmpty ? group.defaultChoice : matches.first);
      } else {
        picked.addAll(matches.take(group.max));
      }
    }
    return picked;
  }
}
