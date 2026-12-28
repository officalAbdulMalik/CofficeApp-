import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/messages.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../menu/presentation/menu_providers.dart';
import '../domain/order.dart';

/// "Order again": puts the order's items back in the cart and opens it.
Future<void> reorder(BuildContext context, WidgetRef ref, Order order) async {
  final menu = ref.read(menuProvider).value;
  if (menu == null) {
    reloadMenu(ref);
    return showMessage(context, context.l10n.errorNetwork);
  }
  final added = ref.read(cartControllerProvider.notifier).reorder(order, menu);
  if (added == 0) {
    return showMessage(context, context.l10n.ordersReorderUnavailable);
  }
  await context.pushNamed(AppRoutes.cart.name);
}
