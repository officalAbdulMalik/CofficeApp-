import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/models/branch.dart';
import '../../../core/models/money_format.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../account/presentation/account_providers.dart';
import '../../branches/presentation/branch_providers.dart';
import '../domain/pickup.dart';
import 'cart_controller.dart';
import 'checkout_controller.dart';
import 'widgets/cart_lines_card.dart';
import 'widgets/cart_totals.dart';
import 'widgets/pickup_card.dart';

/// Lines, pickup (ASAP or a slot), payment, totals and "Pay $X"
/// (section 8, screen 6). Guests sign in here.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  PickupChoice _pickup = const PickupAsap();

  Future<void> _pay() async {
    if (ref.read(sessionControllerProvider) == null) {
      context.goNamed(
        AppRoutes.signIn.name,
        queryParameters: {'from': AppRoutes.cart.path},
      );
      return;
    }
    final order = await ref
        .read(checkoutControllerProvider.notifier)
        .placeOrder(_pickup);
    if (!mounted || order == null) return;
    context.goNamed(
      AppRoutes.orderStatus.name,
      pathParameters: {'orderId': '${order.id}'},
    );
  }

  void _comingSoon() => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.commonComingSoon)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cart = ref.watch(cartControllerProvider);
    final branch = ref.watch(selectedBranchProvider);
    final isPaying = ref.watch(checkoutControllerProvider);
    final isSignedIn = ref.watch(sessionControllerProvider) != null;
    final money = ref.watch(moneyFormatProvider);
    final isPaused = branch?.orderingMode == AppOrderingMode.off;

    if (cart.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: ContentColumn(
            child: Column(
              children: [
                ScreenTitleBar(title: l10n.cartTitle),
                Expanded(
                  child: EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: l10n.cartEmptyTitle,
                    message: l10n.cartEmptyMessage,
                    actionLabel: l10n.cartBrowseMenu,
                    onAction: () => context.goNamed(AppRoutes.menu.name),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: l10n.cartTitle),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen.w,
                    AppSpacing.sm.h,
                    AppSpacing.screen.w,
                    AppSpacing.lg.h,
                  ),
                  children: [
                    CartLinesCard(cart: cart),
                    SizedBox(height: AppSpacing.smd.h),
                    if (branch != null)
                      PickupCard(
                        branch: branch,
                        choice: _pickup,
                        onChanged: (p) => setState(() => _pickup = p),
                      ),
                    SizedBox(height: AppSpacing.smd.h),
                    _PaymentCard(isSignedIn: isSignedIn, onChange: _comingSoon),
                    SizedBox(height: AppSpacing.md.h),
                    CartTotals(cart: cart),
                    if (isPaused) ...[
                      SizedBox(height: AppSpacing.md.h),
                      BrewCard(
                        child: Text(
                          l10n.cartPausedMessage,
                          style: context.text.bodyMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PinnedActionBar(
                child: PrimaryButton(
                  label: isSignedIn
                      ? l10n.cartPay(money(cart.totalMinor))
                      : l10n.cartSignInToPay,
                  isLoading: isPaying,
                  onPressed: isPaused || branch == null ? null : _pay,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentCard extends ConsumerWidget {
  const _PaymentCard({required this.isSignedIn, required this.onChange});

  final bool isSignedIn;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final label = isSignedIn
        ? ref.watch(customerProfileProvider).value?.paymentLabel
        : null;
    return BrewCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.cartPayWith, style: context.text.bodySmall),
                Text(
                  label ?? l10n.cartPayAtCheckout,
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
          if (isSignedIn)
            TextButton(onPressed: onChange, child: Text(l10n.cartChange)),
        ],
      ),
    );
  }
}
