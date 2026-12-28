import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/primary_button.dart';
import '../cart_controller.dart';

/// Sticky "View cart · 2 items  $9.30" bar over the menu. Hidden when empty.
class ViewCartBar extends ConsumerWidget {
  const ViewCartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartControllerProvider);
    if (cart.isEmpty) return const SizedBox.shrink();
    final money = ref.watch(moneyFormatProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.sm.h,
        AppSpacing.screen.w,
        AppSpacing.sm.h,
      ),
      child: PrimaryButton(
        label: context.l10n.menuViewCart(cart.itemCount),
        trailing: money(cart.subtotalMinor),
        onPressed: () {
          // "Added to your cart" would cover the cart's own button.
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          context.pushNamed(AppRoutes.cart.name);
        },
      ),
    );
  }
}
