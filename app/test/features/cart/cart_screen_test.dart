import 'package:brewline_app/core/models/branch.dart';
import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/core/router/routes.dart';
import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/features/cart/presentation/cart_controller.dart';
import 'package:brewline_app/features/cart/presentation/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('shows lines, totals and one pay button', (tester) async {
    await pumpScreen(tester, const CartScreen(), withCart: true);
    expect(find.text(l10n.cartTitle), findsOneWidget);
    expect(find.textContaining('Spanish Latte'), findsOneWidget);
    expect(find.textContaining('Pistachio Croissant'), findsOneWidget);
    expect(find.text(l10n.cartTotal), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);
  });

  testWidgets('an empty cart says so', (tester) async {
    await pumpScreen(tester, const CartScreen());
    expect(find.text(l10n.cartEmptyTitle), findsOneWidget);
  });

  testWidgets('guests are asked to sign in to pay', (tester) async {
    await pumpScreen(tester, const CartScreen(), session: null, withCart: true);
    expect(find.text(l10n.cartSignInToOrder), findsOneWidget);
  });

  testWidgets('a free drink takes the dearest drink off the total', (
    tester,
  ) async {
    final container = await pumpScreen(
      tester,
      const CartScreen(),
      withCart: true,
    );
    final before = container.read(cartControllerProvider);
    await tester.scrollUntilVisible(find.text(l10n.cartUseReward), 200);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    final after = container.read(cartControllerProvider);
    expect(after.discountMinor, before.lines.first.unitPriceMinor);
    expect(after.totalMinor, lessThan(before.totalMinor));
  });

  testWidgets('a paused branch explains why and blocks ordering', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const CartScreen(),
      withCart: true,
      branches: SampleBranchRepository([
        SampleBranchRepository.sampleBranches.first.copyWith(
          orderingMode: AppOrderingMode.off,
        ),
      ]),
    );
    expect(find.text(l10n.cartPausedMessage), findsOneWidget);
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
  });

  testWidgets('a refused order keeps the cart and says why', (tester) async {
    final orders = SampleOrderRepository(clock: () => testNow)
      ..nextError = const NetworkException();
    addTearDown(orders.dispose);
    final router = GoRouter(
      initialLocation: AppRoutes.cart.path,
      routes: [
        for (final route in [AppRoutes.cart, AppRoutes.orderStatus])
          GoRoute(
            name: route.name,
            path: route.path,
            builder: (_, _) => const SizedBox.shrink(),
          ),
      ],
    );
    addTearDown(router.dispose);
    final container = await pumpScreen(
      tester,
      InheritedGoRouter(goRouter: router, child: const CartScreen()),
      withCart: true,
      orders: orders,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.errorNetwork), findsOneWidget);
    expect(container.read(cartControllerProvider).isEmpty, isFalse);

    // Trying again reuses the key, so the café can't get it twice.
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(orders.keys, hasLength(2));
    expect(orders.keys.toSet(), hasLength(1));
    expect(container.read(cartControllerProvider).isEmpty, isTrue);
  });
}
