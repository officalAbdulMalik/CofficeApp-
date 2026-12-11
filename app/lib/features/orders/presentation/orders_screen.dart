import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/segmented_control.dart';
import '../domain/order.dart';
import 'order_providers.dart';
import 'reorder.dart';
import 'widgets/order_card.dart';

/// Active and Past tabs, Reorder on every order, pull to refresh
/// (section 8, screen 8).
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  bool _showActive = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSignedIn = ref.watch(sessionControllerProvider) != null;
    final orders = ref.watch(myOrdersProvider);
    final activeCount = orders.value?.where((o) => o.isActive).length ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen.w,
                  AppSpacing.md.h,
                  AppSpacing.screen.w,
                  AppSpacing.smd.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.navOrders,
                        style: context.text.displayMedium,
                      ),
                    ),
                    SizedBox(height: AppSpacing.smd.h),
                    SegmentedControl<bool>(
                      selected: _showActive,
                      onChanged: (v) => setState(() => _showActive = v),
                      segments: [
                        (true, l10n.ordersActiveTab(activeCount)),
                        (false, l10n.ordersPastTab),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: !isSignedIn
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.ordersGuestTitle,
                        message: l10n.ordersGuestMessage,
                        actionLabel: l10n.ordersSignIn,
                        onAction: () => context.goNamed(
                          AppRoutes.signIn.name,
                          queryParameters: {'from': AppRoutes.orders.path},
                        ),
                      )
                    : switch (orders) {
                        AsyncData(:final value) => _OrderList(
                          orders: value
                              .where((o) => o.isActive == _showActive)
                              .toList(),
                          isActiveTab: _showActive,
                        ),
                        AsyncError() => ErrorState(
                          onRetry: () => ref.invalidate(allOrdersProvider),
                        ),
                        _ => Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.screen.w,
                          ),
                          child: const LoadingSkeleton(),
                        ),
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderList extends ConsumerWidget {
  const _OrderList({required this.orders, required this.isActiveTab});

  final List<Order> orders;
  final bool isActiveTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: isActiveTab ? l10n.ordersNoActiveTitle : l10n.ordersEmptyTitle,
        message: l10n.ordersEmptyMessage,
        actionLabel: l10n.cartBrowseMenu,
        onAction: () => context.goNamed(AppRoutes.menu.name),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(allOrdersProvider),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen.w,
          AppSpacing.xs.h,
          AppSpacing.screen.w,
          AppSpacing.lg.h,
        ),
        itemCount: orders.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm.h),
        itemBuilder: (context, i) {
          final order = orders[i];
          return OrderCard(
            order: order,
            onReorder: () => reorder(context, ref, order),
            onTap: () => context.pushNamed(
              order.isActive
                  ? AppRoutes.orderStatus.name
                  : AppRoutes.orderReceipt.name,
              pathParameters: {'orderId': '${order.id}'},
            ),
          );
        },
      ),
    );
  }
}
