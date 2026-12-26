import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/branch.dart';
import '../../../core/models/money_format.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../menu/presentation/menu_providers.dart';
import '../../rewards/presentation/rewards_providers.dart';
import '../domain/cart.dart';
import '../domain/pickup.dart';
import 'cart_controller.dart';
import 'checkout_controller.dart';
import 'widgets/cart_lines_card.dart';
import 'widgets/cart_reward_card.dart';
import 'widgets/cart_totals.dart';
import 'widgets/pickup_card.dart';

/// Lines, pickup (ASAP or a slot), reward, totals and "Place order"
/// (section 8, screen 6). Guests sign in here.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cart = ref.watch(cartControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: l10n.cartTitle),
              Expanded(
                child: cart.isEmpty
                    ? EmptyState(
                        icon: Icons.shopping_bag_outlined,
                        title: l10n.cartEmptyTitle,
                        message: l10n.cartEmptyMessage,
                        actionLabel: l10n.cartBrowseMenu,
                        onAction: () => context.goNamed(AppRoutes.menu.name),
                      )
                    : _Checkout(cart: cart),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Checkout extends ConsumerStatefulWidget {
  const _Checkout({required this.cart});

  final Cart cart;

  @override
  ConsumerState<_Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends ConsumerState<_Checkout> {
  PickupChoice _pickup = const PickupAsap();

  Future<void> _placeOrder() async {
    if (ref.read(sessionControllerProvider) == null) {
      context.goNamed(
        AppRoutes.signIn.name,
        queryParameters: {'from': AppRoutes.cart.path},
      );
      return;
    }
    // This widget goes away once the cart empties, so keep the router.
    final router = GoRouter.of(context);
    final reward = ref.read(rewardsSummaryProvider).value?.rewards.firstOrNull;
    try {
      final order = await ref
          .read(checkoutControllerProvider.notifier)
          .placeOrder(_pickup, rewardId: reward?.id);
      if (order == null) return;
      router.goNamed(
        AppRoutes.orderStatus.name,
        pathParameters: {'orderId': '${order.id}'},
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _refreshAfter(error);
      showError(context, error);
    }
  }

  /// Shows what changed at the café since the cart was opened.
  void _refreshAfter(ApiException error) {
    ref.invalidate(pickupSlotsProvider);
    switch (error) {
      case SlotFullException():
        setState(() => _pickup = const PickupAsap());
      case SoldOutException():
        reloadMenu(ref);
      case RuleException(rule: ApiRule.rewardUnavailable):
        ref.read(cartControllerProvider.notifier).setReward(isUsed: false);
        ref.invalidate(rewardsSummaryProvider);
      case RuleException():
        ref.invalidate(branchesProvider);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cart = widget.cart;
    final branch = ref.watch(selectedBranchProvider);
    final isSignedIn = ref.watch(sessionControllerProvider) != null;
    final menu = ref.watch(menuProvider).value;
    final soldOutIds = {
      if (menu != null)
        for (final line in cart.lines)
          if (menu.itemById(line.itemId)?.isSoldOut ?? true) line.itemId,
    };
    final canOrder =
        branch != null && branch.isTakingAppOrders && soldOutIds.isEmpty;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen.w,
              AppSpacing.sm.h,
              AppSpacing.screen.w,
              AppSpacing.lg.h,
            ),
            children: [
              if (branch != null && !branch.isTakingAppOrders) ...[
                _NotTakingOrders(branch: branch),
                SizedBox(height: AppSpacing.smd.h),
              ],
              CartLinesCard(cart: cart, soldOutIds: soldOutIds),
              SizedBox(height: AppSpacing.smd.h),
              if (branch != null) ...[
                PickupCard(
                  branch: branch,
                  choice: _pickup,
                  onChanged: (p) => setState(() => _pickup = p),
                ),
                SizedBox(height: AppSpacing.smd.h),
              ],
              if (isSignedIn && cart.hasDrink) const CartRewardCard(),
              const _PaymentCard(),
              SizedBox(height: AppSpacing.md.h),
              CartTotals(cart: cart),
            ],
          ),
        ),
        PinnedActionBar(
          child: PrimaryButton(
            label: isSignedIn
                ? l10n.cartPlaceOrder(
                    ref.watch(moneyFormatProvider)(cart.totalMinor),
                  )
                : l10n.cartSignInToPay,
            isLoading: ref.watch(checkoutControllerProvider),
            onPressed: canOrder ? _placeOrder : null,
          ),
        ),
      ],
    );
  }
}

class _NotTakingOrders extends StatelessWidget {
  const _NotTakingOrders({required this.branch});

  final Branch branch;

  @override
  Widget build(BuildContext context) => BrewCard(
    child: Semantics(
      liveRegion: true,
      child: Text(
        branch.isOpen
            ? context.l10n.cartPausedMessage
            : context.l10n.errorBranchClosed,
        style: context.text.bodyMedium?.copyWith(color: context.colors.danger),
      ),
    ),
  );
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BrewCard(
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined),
          SizedBox(width: AppSpacing.smd.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.cartPayAtPickup, style: context.text.titleSmall),
                Text(l10n.cartPayAtPickupHint, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
