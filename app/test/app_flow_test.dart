import 'package:brewline_app/app.dart';
import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:brewline_app/features/queue/presentation/queue_providers.dart';
import 'package:brewline_app/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fakes.dart';
import 'helpers/l10n.dart';

/// The whole customer journey through the real router: browse as a guest,
/// customize a drink, sign in at checkout, pay, and follow the order.
void main() {
  testWidgets('guest orders a drink end to end', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final orders = SampleOrderRepository(clock: () => testNow);
    addTearDown(orders.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(orders: orders),
          queueClockProvider.overrideWith((ref) => Stream.value(testNow)),
        ],
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.homeTitle), findsOneWidget);

    // Browse the menu and customize a drink.
    await tester.tap(find.text(l10n.navMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spanish Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.pump();
    await tester.tap(find.text(l10n.customizeAddToCart));
    await tester.pumpAndSettle();

    // Back on the menu with one item in the cart; the snack bar that
    // confirms it also opens the cart.
    expect(find.text(l10n.menuViewCart(1)), findsOneWidget);
    await tester.tap(find.text(l10n.customizeViewCart));
    await tester.pumpAndSettle();
    expect(find.text(l10n.cartTitle), findsOneWidget);

    // Guests sign in at checkout and come back to the cart.
    await tester.tap(find.text(l10n.cartSignInToOrder));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '3001234567');
    await tester.pump();
    await tester.tap(find.text(l10n.signInSendCode));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(l10n.cartTitle), findsOneWidget);
    expect(find.text(l10n.cartSignInToOrder), findsNothing);

    // Pay and follow the order.
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.orderReceivedTitle), findsOneWidget);

    final placed = (await orders.watchOrders().first).firstWhere(
      (o) => o.customerId == sara.userId && o.status == OrderStatus.received,
    );
    expect(placed.lines.single.choiceNames, contains('Large'));
    await orders.setStatus(placed.id, OrderStatus.ready);
    await tester.pumpAndSettle();
    expect(find.text(l10n.orderReadyTitle), findsOneWidget);

    // Let the sign-in resend countdown finish.
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('a saved name closes the screen and shows on the account', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(session: sara),
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.accountEdit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Sara Ali');
    await tester.pump();
    await tester.tap(find.text(l10n.commonSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.editProfileTitle), findsNothing);
    expect(find.text(l10n.accountLogOut), findsOneWidget);
  });

  testWidgets('deleting the account leaves its screen', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(session: sara),
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navAccount));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.accountDelete));
    await tester.tap(find.text(l10n.accountDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text(l10n.deleteConfirm));
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteTitle), findsNothing);
    expect(find.text(l10n.signInPhoneTitle), findsOneWidget);
  });

  testWidgets('a sheet covers the tab bar', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(session: sara),
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.navAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.accountLogOut));
    await tester.pumpAndSettle();
    expect(find.text(l10n.accountLogOutTitle), findsOneWidget);
    expect(find.text(l10n.navHome).hitTestable(), findsNothing);
  });

  testWidgets('a light screen opened from a dark one stays readable', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(session: sara),
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    final router = ProviderScope.containerOf(
      tester.element(find.byType(BrewlineApp)),
    ).read(routerProvider);
    // What is behind the clock, so dark means white icons.
    Brightness? iosStatusBar() => SystemChrome.latestStyle?.statusBarBrightness;
    router.go('/orders/live/216');
    await tester.pumpAndSettle();
    expect(iosStatusBar(), Brightness.dark);
    router.go('/orders/216');
    await tester.pumpAndSettle();
    expect(iosStatusBar(), Brightness.light);
  });

  testWidgets('staff land on the queue and switch to the counter', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1180, 820);
    addTearDown(tester.view.reset);

    final orders = SampleOrderRepository(clock: () => testNow);
    addTearDown(orders.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(session: nida, orders: orders),
          queueClockProvider.overrideWith((ref) => Stream.value(testNow)),
        ],
        child: const BrewlineApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.queueColumnNew), findsOneWidget);
    expect(find.text('Hamza'), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.staffOpenPos));
    await tester.pumpAndSettle();
    expect(find.text(l10n.posEmptyTitle), findsOneWidget);

    // A counter sale shows up on the bar queue.
    await tester.tap(find.text('Flat White').first);
    await tester.pump();
    await tester.tap(find.text(l10n.posPayCash));
    await tester.pumpAndSettle();
    final counter = (await orders.watchOrders().first).where(
      (o) => o.channel == OrderChannel.counter && o.isActive,
    );
    expect(counter.length, 2);
  });
}
