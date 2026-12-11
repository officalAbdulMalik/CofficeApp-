import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:brewline_app/features/cart/domain/cart.dart';
import 'package:brewline_app/features/cart/presentation/cart_controller.dart';
import 'package:brewline_app/features/menu/data/sample_menu.dart';
import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:brewline_app/features/queue/presentation/queue_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_fakes.dart';
import 'pump_brew.dart';

/// Two Spanish Lattes and a croissant, as on the cart artboard.
List<CartLine> get sampleCartLines {
  final latte = SampleMenu.menu.itemById(1)!;
  final croissant = SampleMenu.menu.itemById(15)!;
  return [
    CartLine.fromItem(
      latte,
      choices: [
        for (final g in latte.groups)
          if (g.isPrimary) g.defaultChoice,
      ],
      qty: 2,
    ),
    CartLine.fromItem(croissant, choices: const []),
  ];
}

/// Pumps one screen on sample data, outside the router. Returns the
/// container so a test can read or change state.
Future<ProviderContainer> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Session? session = sara,
  AppShell shell = AppShell.customer,
  AppThemeId? theme,
  Size? size,
  double textScale = 1,
  bool withCart = false,
  SampleOrderRepository? orders,
}) async {
  final container = ProviderContainer(
    overrides: [
      ...appOverrides(session: session, orders: orders),
      queueClockProvider.overrideWith((ref) => Stream.value(testNow)),
    ],
  );
  addTearDown(container.dispose);
  if (withCart) {
    final cart = container.read(cartControllerProvider.notifier);
    sampleCartLines.forEach(cart.add);
  }
  final isStaff = shell == AppShell.staff;
  await pumpBrew(
    tester,
    UncontrolledProviderScope(container: container, child: screen),
    size: size ?? (isStaff ? const Size(1180, 820) : const Size(390, 844)),
    textScale: textScale,
    theme: theme ?? (isStaff ? AppThemeId.barDark : AppThemeId.light),
    shell: shell,
    wrapInScaffold: false,
  );
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}
