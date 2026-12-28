import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/money_format.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../cart/presentation/widgets/cart_totals.dart';
import '../domain/order.dart';
import 'order_providers.dart';
import 'reorder.dart';
import 'widgets/order_dates.dart';
import 'widgets/order_text.dart';
import 'widgets/payment_text.dart';

/// Items, branch, payment, stamps earned, receipt and "Report a problem"
/// (section 8, screen 9).
class OrderReceiptScreen extends ConsumerWidget {
  const OrderReceiptScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: switch (order) {
            AsyncData(:final value) => _Receipt(order: value),
            AsyncError(error: NotFoundException()) => Column(
              children: [
                ScreenTitleBar(title: l10n.navOrders),
                Expanded(
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: l10n.orderNotFound,
                  ),
                ),
              ],
            ),
            AsyncError() => Column(
              children: [
                ScreenTitleBar(title: l10n.navOrders),
                Expanded(
                  child: ErrorState(onRetry: () => reloadOrder(ref, orderId)),
                ),
              ],
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _Receipt extends ConsumerWidget {
  const _Receipt({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final receipt = switch (order.receiptUrl) {
      final String url => Uri.tryParse(url),
      null => null,
    };
    return Column(
      children: [
        ScreenTitleBar(title: l10n.orderTitle(order.code)),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen.w,
              AppSpacing.sm.h,
              AppSpacing.screen.w,
              AppSpacing.lg.h,
            ),
            children: [
              _StatusBanner(order: order),
              SizedBox(height: AppSpacing.smd.h),
              BrewCard(
                child: Column(
                  children: [
                    for (final line in order.lines) _ReceiptLine(line: line),
                    const Divider(),
                    SizedBox(height: AppSpacing.xs.h),
                    TotalRow(
                      label: l10n.cartSubtotal,
                      value: money(order.subtotalMinor),
                    ),
                    if (order.discountMinor > 0)
                      TotalRow(
                        label: l10n.orderDiscount,
                        value: money(-order.discountMinor),
                      ),
                    if (order.taxMinor > 0)
                      TotalRow(
                        label: l10n.orderTax,
                        value: money(order.taxMinor),
                      ),
                    if (order.tipMinor > 0)
                      TotalRow(
                        label: l10n.orderTip,
                        value: money(order.tipMinor),
                      ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.smd.h),
              BrewCard(
                child: Column(
                  children: [
                    _InfoRow(label: l10n.orderBranch, value: order.branchName),
                    _InfoRow(
                      label: l10n.orderPayment,
                      value: order.paymentText(l10n),
                    ),
                    _InfoRow(
                      label: l10n.orderStampsEarned,
                      value: l10n.orderStampsValue(order.stampsEarned),
                      isPositive: order.stampsEarned > 0,
                    ),
                    TotalRow(
                      label: l10n.cartTotal,
                      value: money(order.totalMinor),
                      isStrong: true,
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.smd.h),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.orderGetReceipt,
                      onPressed: receipt == null
                          ? null
                          : () => openLink(context, receipt),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.orderReportProblem,
                      onPressed: () => context.pushNamed(
                        AppRoutes.help.name,
                        queryParameters: {'order': '${order.id}'},
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        PinnedActionBar(
          child: PrimaryButton(
            label: l10n.orderAgain,
            onPressed: () => reorder(context, ref, order),
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    // When it was handed over, not when it was planned for.
    final pickedUpAt = order.statusChangedAt ?? order.pickupAt;
    final day = orderDayLabel(context, pickedUpAt).toLowerCase();
    final time = orderTimeLabel(context, pickedUpAt);
    final (text, bg, fg, icon) = switch (order.status) {
      OrderStatus.pickedUp => (
        l10n.orderPickedUpAt(day, time),
        c.successSoft,
        c.onSuccessSoft,
        Icons.check_circle_rounded,
      ),
      OrderStatus.cancelled => (
        l10n.ordersCancelled,
        c.dangerSoft,
        c.danger,
        Icons.cancel_outlined,
      ),
      OrderStatus.ready => (
        l10n.orderReadyTitle,
        c.successSoft,
        c.onSuccessSoft,
        Icons.check_circle_rounded,
      ),
      OrderStatus.received || OrderStatus.making => (
        l10n.orderInProgress,
        c.accentSoft,
        c.onAccentSoft,
        Icons.schedule_rounded,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.smd.w,
        vertical: AppSpacing.smd.h,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Text(
              text,
              style: context.text.labelLarge?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptLine extends ConsumerWidget {
  const _ReceiptLine({required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatProvider);
    final title = line.qty > 1
        ? '${line.qty}× ${line.titleWithSize}'
        : line.titleWithSize;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                if (line.detail.isNotEmpty)
                  Text(line.detail, style: context.text.bodySmall),
              ],
            ),
          ),
          Text(
            money(line.totalMinor),
            style: AppTypography.numeric(
              15,
            ).copyWith(color: context.colors.ink),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isPositive = false,
  });

  final String label;
  final String value;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodySmall)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.labelLarge?.copyWith(
                color: isPositive ? c.success : c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
