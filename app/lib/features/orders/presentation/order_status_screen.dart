import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/money_format.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/on_inverse.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_steps.dart';
import '../data/order_repository.dart';
import '../domain/order.dart';
import 'order_providers.dart';
import 'widgets/order_dates.dart';
import 'widgets/shelf_card.dart';

/// Live order status: 3 steps, shelf code and name on cup, "I'm running
/// late" (section 8, screen 7).
class OrderStatusScreen extends ConsumerWidget {
  const OrderStatusScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      // Around the scaffold, so its messages are readable on the dark too.
      child: OnInverse(
        child: Scaffold(
          backgroundColor: context.colors.inverse,
          body: SafeArea(
            child: ContentColumn(
              child: switch (order) {
                AsyncData(:final value) => _Status(order: value),
                AsyncError(error: NotFoundException()) => EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: context.l10n.orderNotFound,
                  actionLabel: context.l10n.navOrders,
                  onAction: () => context.goNamed(AppRoutes.orders.name),
                ),
                AsyncError() => ErrorState(
                  onRetry: () => reloadOrder(ref, orderId),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Status extends ConsumerWidget {
  const _Status({required this.order});

  final Order order;

  Future<void> _runningLate(BuildContext context, WidgetRef ref) async {
    try {
      final moved = await ref
          .read(orderRepositoryProvider)
          .delayPickup(order.id);
      if (!context.mounted) return;
      final newTime = orderTimeLabel(context, moved.pickupAt);
      showMessage(context, context.l10n.orderLateConfirmed(newTime));
    } on ApiException catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final (title, body) = switch (order.status) {
      OrderStatus.received => (l10n.orderReceivedTitle, l10n.orderReceivedBody),
      OrderStatus.making => (l10n.orderMakingTitle, l10n.orderMakingBody),
      OrderStatus.ready => (
        l10n.orderReadyTitle,
        switch (order.shelfCode) {
          final String shelf => l10n.orderReadyBody(shelf),
          null => l10n.orderReadyBodyNoShelf,
        },
      ),
      OrderStatus.pickedUp => (
        l10n.orderPickedUpTitle,
        order.stampsEarned > 0
            ? l10n.orderPickedUpBody
            : l10n.orderPickedUpBodyNoStamps,
      ),
      OrderStatus.cancelled => (
        l10n.orderCancelledTitle,
        [
          if (order.paymentStatus == PaymentStatus.refunded)
            l10n.orderCancelledRefunded
          else
            l10n.orderCancelledBody,
          if (order.cancelReason case final String reason)
            l10n.orderCancelledReason(reason),
        ].join('\n'),
      ),
    };
    final overline = order.status == OrderStatus.ready
        ? l10n.orderReadyNow
        : l10n.orderReadyAt(orderTimeLabel(context, order.pickupAt));

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen.w,
            AppSpacing.smd.h,
            AppSpacing.screen.w,
            0,
          ),
          child: Row(
            children: [
              AppBackButton(
                isOnInverse: true,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.goNamed(AppRoutes.orders.name),
              ),
              Expanded(
                child: Text(
                  l10n.orderTitle(order.code),
                  textAlign: TextAlign.center,
                  style: context.text.labelLarge,
                ),
              ),
              SizedBox(width: AppSpacing.xxl.w),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen.w,
              AppSpacing.xl.h,
              AppSpacing.screen.w,
              AppSpacing.lg.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (order.isActive)
                  Text(
                    overline.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: c.accentLight,
                      letterSpacing: 1,
                    ),
                  ),
                SizedBox(height: AppSpacing.sm.h),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.text.displaySmall,
                  ),
                ),
                SizedBox(height: AppSpacing.smd.h),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: c.onInverseMuted,
                  ),
                ),
                if (order.isActive && order.isPaymentDue) ...[
                  SizedBox(height: AppSpacing.smd.h),
                  Text(
                    l10n.orderToPay(
                      ref.watch(moneyFormatProvider)(order.totalMinor),
                    ),
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall,
                  ),
                ],
                if (order.status != OrderStatus.cancelled) ...[
                  SizedBox(height: AppSpacing.xl.h),
                  StatusSteps(
                    isOnInverse: true,
                    currentIndex: order.status.stepIndex,
                    labels: [
                      l10n.orderStatusReceived,
                      l10n.orderStatusMaking,
                      l10n.orderStepReady,
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  ShelfCard(
                    shelfCode: order.shelfCode,
                    nameOnCup: order.customerName,
                  ),
                ],
              ],
            ),
          ),
        ),
        PinnedActionBar(
          secondary: order.isActive && order.status != OrderStatus.ready
              ? TextButton(
                  onPressed: () => _runningLate(context, ref),
                  style: TextButton.styleFrom(foregroundColor: c.onInverse),
                  child: Text(l10n.orderRunningLate),
                )
              : null,
          child: PrimaryButton(
            tone: PrimaryButtonTone.inverse,
            label: l10n.orderViewDetails,
            onPressed: () => context.pushNamed(
              AppRoutes.orderReceipt.name,
              pathParameters: {'orderId': '${order.id}'},
            ),
          ),
        ),
      ],
    );
  }
}
