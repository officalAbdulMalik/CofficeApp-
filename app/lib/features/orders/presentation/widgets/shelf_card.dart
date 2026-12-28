import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';

/// Amber card with the pickup shelf and the name on the cup.
class ShelfCard extends StatelessWidget {
  const ShelfCard({
    super.key,
    required this.shelfCode,
    required this.nameOnCup,
  });

  /// Null until the order is ready.
  final String? shelfCode;
  final String nameOnCup;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final label = context.text.labelSmall?.copyWith(color: c.onAccentSoft);
    final shelf = shelfCode;
    return Container(
      padding: EdgeInsets.all(AppSpacing.mdl.r),
      decoration: BoxDecoration(
        color: c.accentLight,
        borderRadius: BorderRadius.circular(AppRadius.hero.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.orderPickupShelf, style: label),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    shelf ?? l10n.orderShelfPending,
                    style: AppTypography.numeric(
                      shelf == null ? 19 : 34,
                      display: true,
                    ).copyWith(color: c.inverse),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.orderNameOnCup, style: label),
                Text(
                  nameOnCup.toUpperCase(),
                  textAlign: TextAlign.end,
                  style: context.text.titleLarge?.copyWith(
                    color: c.inverse,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
