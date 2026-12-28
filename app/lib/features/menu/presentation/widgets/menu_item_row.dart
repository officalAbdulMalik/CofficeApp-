import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/item_thumb.dart';
import '../../domain/menu_item.dart';
import 'item_kind_icon.dart';

/// Menu list row. Sold-out items are dimmed, labelled and not tappable.
class MenuItemRow extends ConsumerWidget {
  const MenuItemRow({
    super.key,
    required this.item,
    required this.onTap,
    this.trailing,
  });

  final MenuItem item;
  final VoidCallback onTap;

  /// Replaces the price, e.g. a "+" button on Home.
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final money = ref.watch(moneyFormatProvider);
    final soldOut = item.isSoldOut;
    final muted = soldOut ? c.inkDisabled : null;
    return Semantics(
      button: true,
      enabled: !soldOut,
      child: InkWell(
        onTap: soldOut ? null : onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
          child: Row(
            children: [
              ItemThumb(icon: item.kind.icon, isDimmed: soldOut),
              SizedBox(width: AppSpacing.smd.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: context.text.titleSmall?.copyWith(color: muted),
                    ),
                    Text(
                      soldOut
                          ? context.l10n.menuSoldOutToday
                          : item.description,
                      style: context.text.bodySmall?.copyWith(
                        color: soldOut ? c.danger : null,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              trailing ??
                  Text(
                    money(item.priceMinor),
                    style: AppTypography.numeric(
                      15,
                    ).copyWith(color: muted ?? c.ink),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
