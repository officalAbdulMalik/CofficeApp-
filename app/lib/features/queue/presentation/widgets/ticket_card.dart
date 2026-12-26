import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../orders/domain/order.dart';
import '../../../orders/presentation/widgets/order_dates.dart';
import '../../domain/ticket_urgency.dart';

/// One bar ticket: name, channel, time waiting, drink lines in build order
/// and one big action button (section 9).
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.order,
    required this.now,
    required this.onAction,
    required this.onCancel,
    this.isBusy = false,
  });

  final Order order;
  final DateTime now;
  final VoidCallback onAction;
  final VoidCallback onCancel;

  /// A change to this ticket is on its way to the server.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final (actionLabel, actionBg) = switch (order.status) {
      OrderStatus.received => (l10n.queueStart, c.accentLight),
      OrderStatus.making => (l10n.queueReady, c.success),
      _ => (l10n.queuePickedUp, c.inkMuted),
    };
    return BrewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm.w,
                  runSpacing: AppSpacing.xs.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      order.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    _ChannelTag(order: order),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Flexible(
                child: _WaitLabel(order: order, now: now),
              ),
              IconButton(
                tooltip: l10n.queueCancel,
                onPressed: isBusy ? null : onCancel,
                iconSize: AppSizes.iconSm.r,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          _TicketNotes(order: order),
          SizedBox(height: AppSpacing.sm.h),
          for (final line in order.lines)
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
              child: Text(
                [
                  if (line.qty > 1) '${line.qty}× ${line.name}' else line.name,
                  ...line.choiceNames,
                ].join(' · '),
                style: context.text.bodyMedium,
              ),
            ),
          SizedBox(height: AppSpacing.sm.h),
          FilledButton(
            onPressed: isBusy ? null : onAction,
            style: FilledButton.styleFrom(
              backgroundColor: actionBg,
              foregroundColor: c.onPrimary,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _ChannelTag extends StatelessWidget {
  const _ChannelTag({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final shelf = order.shelfCode;
    final label = order.status == OrderStatus.ready && shelf != null
        ? l10n.queueShelf(shelf)
        : switch (order.channel) {
            OrderChannel.app => l10n.queueChannelApp(
              orderTimeLabel(context, order.pickupAt),
            ),
            OrderChannel.web => l10n.queueChannelWeb,
            OrderChannel.counter => l10n.queueChannelCounter,
            OrderChannel.table => order.tableLabel ?? l10n.queueChannelTable,
          };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: AppSpacing.xxs.h,
      ),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.xs.r),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(color: c.inkMuted),
      ),
    );
  }
}

/// Order code, what is still to pay, and whether the customer runs late.
class _TicketNotes extends ConsumerWidget {
  const _TicketNotes({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final money = ref.watch(moneyFormatProvider);
    final style = context.text.labelMedium;
    return Wrap(
      spacing: AppSpacing.sm.w,
      children: [
        Text(order.code, style: style?.copyWith(color: c.inkMuted)),
        if (order.isPaymentDue)
          Text(
            l10n.queueToPay(money(order.totalMinor)),
            style: style?.copyWith(color: c.accentLight),
          ),
        if (order.lateMinutes > 0)
          Text(
            l10n.queueLate(order.lateMinutes),
            style: style?.copyWith(color: c.accentLight),
          ),
      ],
    );
  }
}

class _WaitLabel extends StatelessWidget {
  const _WaitLabel({required this.order, required this.now});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final waited = now.difference(order.waitingSince);
    final minutes = waited.inMinutes;
    final urgency = TicketUrgency.of(waited);
    final isReady = order.status == OrderStatus.ready;
    final text = minutes < 1
        ? l10n.queueJustNow
        : isReady
        ? l10n.queueWaitingMinutes(minutes)
        : l10n.queueMinutes(minutes);
    final (Color color, IconData? icon) = switch (urgency) {
      TicketUrgency.onTime => (c.inkMuted, null),
      TicketUrgency.slow => (c.accentLight, Icons.schedule_rounded),
      TicketUrgency.late => (c.danger, Icons.warning_amber_rounded),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.iconSm.r, color: color),
          SizedBox(width: AppSpacing.xxs.w),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.end,
            style: context.text.labelMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
