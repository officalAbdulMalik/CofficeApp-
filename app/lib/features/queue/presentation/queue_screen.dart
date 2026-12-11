import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/branch.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/error_state.dart';
import '../../branches/data/branch_repository.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';
import 'queue_providers.dart';
import 'widgets/ordering_mode_switch.dart';
import 'widgets/sold_out_bar.dart';
import 'widgets/ticket_card.dart';

/// Barista queue on the tablet: New / Making / Ready, the app orders switch
/// and the sold-out bar (section 9).
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final columns = ref.watch(queueColumnsProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg.w,
            AppSpacing.mdl.h,
            AppSpacing.lg.w,
            AppSpacing.md.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              SizedBox(height: AppSpacing.md.h),
              Expanded(
                child: switch (columns) {
                  AsyncData(:final value) => _Columns(columns: value),
                  AsyncError() => ErrorState(
                    onRetry: () => ref.invalidate(allOrdersProvider),
                  ),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
              SizedBox(height: AppSpacing.md.h),
              const _Footer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final branch = ref.watch(selectedBranchProvider);
    final barista = ref.watch(sessionControllerProvider)?.displayName ?? '';
    final mode = branch?.orderingMode ?? AppOrderingMode.on;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md.w,
      runSpacing: AppSpacing.sm.h,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.queueTitle, style: context.text.headlineMedium),
            ),
            if (branch != null)
              Text(
                l10n.queueSubtitle(branch.area, barista, branch.waitMinutes),
                style: context.text.bodySmall,
              ),
            SizedBox(height: AppSpacing.xs.h),
            OrderingModeNote(mode: mode),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OrderingModeSwitch(
              mode: mode,
              onChanged: (next) {
                if (branch == null) return;
                ref
                    .read(branchRepositoryProvider)
                    .setOrderingMode(branch.id, next);
              },
            ),
            SizedBox(width: AppSpacing.sm.w),
            IconButton(
              tooltip: l10n.staffOpenPos,
              onPressed: () => context.goNamed(AppRoutes.staffPos.name),
              icon: const Icon(Icons.point_of_sale_rounded),
            ),
            IconButton(
              tooltip: l10n.accountLogOut,
              onPressed: () =>
                  ref.read(sessionControllerProvider.notifier).signOut(),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _Columns extends ConsumerWidget {
  const _Columns({required this.columns});

  final Map<OrderStatus, List<Order>> columns;

  static OrderStatus _next(OrderStatus status) => switch (status) {
    OrderStatus.received => OrderStatus.making,
    OrderStatus.making => OrderStatus.ready,
    _ => OrderStatus.pickedUp,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final now = ref.watch(queueClockProvider).value ?? DateTime.now();
    final titles = {
      OrderStatus.received: (l10n.queueColumnNew, c.accentLight),
      OrderStatus.making: (l10n.queueColumnMaking, c.accent),
      OrderStatus.ready: (l10n.queueColumnReady, c.success),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: status, value: (title, dot)) in titles.entries)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Row(
                      children: [
                        Container(
                          width: AppSizes.statusDot.r,
                          height: AppSizes.statusDot.r,
                          decoration: BoxDecoration(
                            color: dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                        Text(title, style: context.text.titleSmall),
                        SizedBox(width: AppSpacing.sm.w),
                        Text(
                          '${columns[status]?.length ?? 0}',
                          style: context.text.labelMedium?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  Expanded(
                    child: ListView.separated(
                      itemCount: columns[status]?.length ?? 0,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: AppSpacing.sm.h),
                      itemBuilder: (context, i) {
                        final order = columns[status]![i];
                        return TicketCard(
                          order: order,
                          now: now,
                          onAction: () => ref
                              .read(orderRepositoryProvider)
                              .setStatus(order.id, _next(order.status)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(child: SoldOutBar()),
        SizedBox(width: AppSpacing.md.w),
        Text(
          context.l10n.queueOnline,
          style: context.text.labelMedium?.copyWith(
            color: context.colors.success,
          ),
        ),
      ],
    );
  }
}
