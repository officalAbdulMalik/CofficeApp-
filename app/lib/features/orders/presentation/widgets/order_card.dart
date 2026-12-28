import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../domain/order.dart';
import 'order_dates.dart';
import 'order_text.dart';

/// One order in the history list with its Reorder button.
class OrderCard extends ConsumerWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    required this.onReorder,
  });

  final Order order;
  final VoidCallback onTap;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final area = order.branchName.split(' · ').last;
    final status = switch (order.status) {
      OrderStatus.received => l10n.orderStatusReceived,
      OrderStatus.making => l10n.orderStatusMaking,
      OrderStatus.ready => switch (order.shelfCode) {
        final String shelf => l10n.orderStatusReadyShelf(shelf),
        null => l10n.orderStatusReady,
      },
      OrderStatus.pickedUp when order.isFreeReward => l10n.ordersFreeReward,
      OrderStatus.pickedUp => order.tableLabel ?? l10n.ordersPickedUp,
      OrderStatus.cancelled => l10n.ordersCancelled,
    };
    final amount = order.isFreeReward
        ? money(order.subtotalMinor)
        : money(order.totalMinor);
    return BrewCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${orderDayLabel(context, order.placedAt)} · $area',
                  style: context.text.bodySmall,
                ),
                Text(order.itemsSummary, style: context.text.titleSmall),
                Text('$amount · $status', style: context.text.bodySmall),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          OutlinedButton(
            onPressed: onReorder,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(
                AppSizes.touchTarget,
                AppSizes.touchTarget,
              ),
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.smd.w),
            ),
            child: Text(l10n.ordersReorder),
          ),
        ],
      ),
    );
  }
}
