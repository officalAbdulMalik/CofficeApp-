import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:brewline_app/features/account/presentation/account_screen.dart';
import 'package:brewline_app/features/account/presentation/delete_account_screen.dart';
import 'package:brewline_app/features/account/presentation/edit_profile_screen.dart';
import 'package:brewline_app/features/account/presentation/help_screen.dart';
import 'package:brewline_app/features/day_close/presentation/day_close_screen.dart';
import 'package:brewline_app/features/notifications/presentation/inbox_screen.dart';
import 'package:brewline_app/features/auth/presentation/sign_in_screen.dart';
import 'package:brewline_app/features/cart/presentation/cart_screen.dart';
import 'package:brewline_app/features/design_gallery/presentation/design_gallery_screen.dart';
import 'package:brewline_app/features/home/presentation/home_screen.dart';
import 'package:brewline_app/features/menu/presentation/customize_screen.dart';
import 'package:brewline_app/features/menu/presentation/menu_screen.dart';
import 'package:brewline_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:brewline_app/features/orders/presentation/order_receipt_screen.dart';
import 'package:brewline_app/features/orders/presentation/order_status_screen.dart';
import 'package:brewline_app/features/orders/presentation/orders_screen.dart';
import 'package:brewline_app/features/pos/presentation/pos_screen.dart';
import 'package:brewline_app/features/queue/presentation/queue_screen.dart';
import 'package:brewline_app/features/rewards/presentation/rewards_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fakes.dart';
import '../helpers/pump_screen.dart';

/// Every screen must render without overflow on these devices and text
/// scales (INSTRUCTIONS.md 14.5). Add each new screen to [screens].
const devices = <String, Size>{
  'iPhone SE 1st gen': Size(320, 568),
  'iPhone SE': Size(375, 667),
  'Pixel 7': Size(412, 915),
  'iPhone 15': Size(390, 844),
  'iPhone 15 Pro Max': Size(430, 932),
  'iPad Air': Size(820, 1180),
};

const textScales = [1.0, 1.3, 2.0];

/// Staff screens run on the counter tablet only.
const tabletDevices = <String, Size>{
  'iPad mini': Size(744, 1133),
  'iPad Air': Size(820, 1180),
  'iPad Air landscape': Size(1180, 820),
};

class ScreenSpec {
  const ScreenSpec(
    this.build, {
    this.session = sara,
    this.shell = AppShell.customer,
    this.themes = const [AppThemeId.light],
    this.withCart = false,
  });

  final Widget Function() build;
  final Session? session;
  final AppShell shell;
  final List<AppThemeId> themes;

  /// Starts with a drink and a pastry in the cart.
  final bool withCart;

  Map<String, Size> get sizes =>
      shell == AppShell.staff ? tabletDevices : devices;
}

final screens = <String, ScreenSpec>{
  'DesignGallery': ScreenSpec(
    () => const DesignGalleryScreen(),
    themes: AppThemeId.values,
  ),
  'Onboarding': ScreenSpec(() => const OnboardingScreen(), session: null),
  'SignIn': ScreenSpec(() => const SignInScreen(), session: null),
  'Home': ScreenSpec(() => const HomeScreen()),
  'Menu': ScreenSpec(() => const MenuScreen(), withCart: true),
  'Customize': ScreenSpec(() => const CustomizeScreen(itemId: 1)),
  'Cart': ScreenSpec(() => const CartScreen(), withCart: true),
  'OrderStatus': ScreenSpec(() => const OrderStatusScreen(orderId: 214)),
  'Orders': ScreenSpec(() => const OrdersScreen()),
  'OrderReceipt': ScreenSpec(() => const OrderReceiptScreen(orderId: 209)),
  'Rewards': ScreenSpec(() => const RewardsScreen()),
  'Account': ScreenSpec(() => const AccountScreen()),
  'EditProfile': ScreenSpec(() => const EditProfileScreen()),
  'Help': ScreenSpec(() => const HelpScreen(orderId: 214)),
  'Inbox': ScreenSpec(() => const InboxScreen()),
  'DeleteAccount': ScreenSpec(() => const DeleteAccountScreen()),
  'Queue': ScreenSpec(
    () => const QueueScreen(),
    session: nida,
    shell: AppShell.staff,
    themes: const [AppThemeId.barDark],
  ),
  'Pos': ScreenSpec(
    () => const PosScreen(),
    session: nida,
    shell: AppShell.staff,
    themes: const [AppThemeId.barDark],
  ),
  'DayClose': ScreenSpec(
    () => const DayCloseScreen(),
    session: nida,
    shell: AppShell.staff,
    themes: const [AppThemeId.barDark],
  ),
};

/// Lazy lists only build what is visible, so scroll through every main
/// scrollable and check each page for layout errors.
Future<void> _scrollToEnd(WidgetTester tester) async {
  final scrollables = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (scrollables.evaluate().isEmpty) return;
  final scrollable = scrollables.first;
  for (var page = 0; page < 60; page++) {
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(position.pixels + position.viewportDimension * 0.8);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  for (final MapEntry(key: name, value: spec) in screens.entries) {
    for (final MapEntry(key: device, value: size) in spec.sizes.entries) {
      for (final scale in textScales) {
        for (final theme in spec.themes) {
          testWidgets('$name · $device · ${scale}x · ${theme.name}', (
            tester,
          ) async {
            await pumpScreen(
              tester,
              spec.build(),
              session: spec.session,
              shell: spec.shell,
              withCart: spec.withCart,
              size: size,
              textScale: scale,
              theme: theme,
            );
            await tester.pump(const Duration(milliseconds: 100));
            expect(tester.takeException(), isNull);
            await _scrollToEnd(tester);
          });
        }
      }
    }
  }
}
