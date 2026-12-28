import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../orders/domain/order.dart';
import '../../../orders/presentation/reorder.dart';
import '../../../orders/presentation/widgets/order_text.dart';

/// Dark "Your usual" card with one-tap "Order again".
class UsualCard extends ConsumerWidget {
  const UsualCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final money = ref.watch(moneyFormatProvider);
    final first = order.lines.first;
    final more = order.lines.length - 1;
    final detail = [
      if (first.detail.isNotEmpty) first.detail,
      if (more > 0) l10n.homeUsualMore(more),
      // What it costs again: a free drink only counted that one time.
      money(order.subtotalMinor + order.taxMinor),
    ].join(' · ');
    return BrewCard(
      tone: BrewCardTone.inverse,
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.homeYourUsual.toUpperCase(),
              style: context.text.labelSmall?.copyWith(
                color: c.onInverseMuted,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(first.titleWithSize, style: context.text.headlineSmall),
            Text(detail, style: context.text.bodySmall),
            SizedBox(height: AppSpacing.md.h),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.accentLight,
                foregroundColor: c.inverse,
              ),
              onPressed: () => reorder(context, ref, order),
              child: Text(l10n.homeOrderAgain),
            ),
          ],
        ),
      ),
    );
  }
}
