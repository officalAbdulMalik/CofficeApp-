import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../domain/cart.dart';

/// Subtotal, tax, total and the stamps this order earns.
class CartTotals extends ConsumerWidget {
  const CartTotals({super.key, required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TotalRow(label: l10n.cartSubtotal, value: money(cart.subtotalMinor)),
        if (cart.discountMinor > 0)
          TotalRow(
            label: l10n.cartRewardDiscount,
            value: money(-cart.discountMinor),
          ),
        if (cart.taxRateBp > 0)
          TotalRow(label: l10n.cartTax, value: money(cart.taxMinor)),
        TotalRow(
          label: l10n.cartTotal,
          value: money(cart.totalMinor),
          isStrong: true,
        ),
        if (cart.stampsToEarn > 0) ...[
          SizedBox(height: AppSpacing.xs.h),
          Text(
            l10n.cartStampsToEarn(cart.stampsToEarn),
            style: context.text.labelMedium?.copyWith(
              color: context.colors.success,
            ),
          ),
        ],
      ],
    );
  }
}

/// Label on the left, amount on the right.
class TotalRow extends StatelessWidget {
  const TotalRow({
    super.key,
    required this.label,
    required this.value,
    this.isStrong = false,
  });

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: isStrong
                  ? context.text.titleMedium
                  : context.text.bodySmall,
            ),
          ),
          Text(
            value,
            style: AppTypography.numeric(
              isStrong ? 17 : 14,
            ).copyWith(color: isStrong ? c.ink : c.inkMuted),
          ),
        ],
      ),
    );
  }
}
