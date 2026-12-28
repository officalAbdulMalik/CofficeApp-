import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/onboarding_controller.dart';
import '../core/auth/session_controller.dart';
import '../core/router/route_guard.dart';
import '../core/router/routes.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/account/presentation/delete_account_screen.dart';
import '../features/account/presentation/edit_profile_screen.dart';
import '../features/account/presentation/help_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/customer_shell/presentation/customer_shell_screen.dart';
import '../features/day_close/presentation/day_close_screen.dart';
import '../features/design_gallery/presentation/design_gallery_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/menu/presentation/customize_screen.dart';
import '../features/menu/presentation/menu_screen.dart';
import '../features/notifications/presentation/inbox_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/orders/presentation/order_receipt_screen.dart';
import '../features/orders/presentation/order_status_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/pos/presentation/pos_screen.dart';
import '../features/queue/presentation/queue_screen.dart';
import '../features/rewards/presentation/rewards_screen.dart';

/// Builds the route tree. Lives outside `core` because it wires feature
/// screens together; paths, names and redirect rules stay in `core/router`.
final routerProvider = Provider<GoRouter>((ref) {
  late final GoRouter router;

  String? redirect(String location) => resolveRedirect(
    location: location,
    session: ref.read(sessionControllerProvider),
    hasSeenOnboarding: ref.read(onboardingControllerProvider),
    isDeveloperBuild: kDebugMode,
  );

  // Re-run redirects whenever sign-in or onboarding state changes. Only who is
  // signed in matters: a refresh rebuilds the screen on top, so a new name
  // must not cause one while "Your details" is still open.
  final refresh = ValueNotifier(0);
  ref
    ..listen(sessionControllerProvider.select((s) => (s?.userId, s?.role)), (
      _,
      _,
    ) {
      // A refresh only checks the page below the screens opened on top, so
      // a sign-out would leave one of those open with no one signed in.
      final target = redirect(router.state.uri.toString());
      if (ref.read(sessionControllerProvider) == null && target != null) {
        router.go(target);
      } else {
        refresh.value++;
      }
    })
    ..listen(onboardingControllerProvider, (_, _) => refresh.value++);

  final rootKey = GlobalKey<NavigatorState>();

  /// A screen pushed over the tabs (no bottom bar), nested under [parent]
  /// so back returns to that tab.
  GoRoute overTabs(
    AppRoute route,
    AppRoute parent,
    Widget Function(GoRouterState state) builder,
  ) => GoRoute(
    name: route.name,
    path: route.path.substring(parent.path.length + 1),
    parentNavigatorKey: rootKey,
    builder: (_, state) => builder(state),
  );

  int idParam(GoRouterState state, String name) =>
      int.tryParse(state.pathParameters[name] ?? '') ?? -1;

  router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.home.path,
    refreshListenable: refresh,
    redirect: (_, state) => redirect(state.uri.toString()),
    routes: [
      _route(AppRoutes.onboarding, const OnboardingScreen()),
      _route(AppRoutes.signIn, const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            CustomerShellScreen(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [_route(AppRoutes.home, const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              _route(
                AppRoutes.menu,
                const MenuScreen(),
                routes: [
                  overTabs(
                    AppRoutes.menuItem,
                    AppRoutes.menu,
                    (s) => CustomizeScreen(itemId: idParam(s, 'itemId')),
                  ),
                  overTabs(
                    AppRoutes.cart,
                    AppRoutes.menu,
                    (_) => const CartScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _route(
                AppRoutes.orders,
                const OrdersScreen(),
                routes: [
                  overTabs(
                    AppRoutes.orderStatus,
                    AppRoutes.orders,
                    (s) => OrderStatusScreen(orderId: idParam(s, 'orderId')),
                  ),
                  overTabs(
                    AppRoutes.orderReceipt,
                    AppRoutes.orders,
                    (s) => OrderReceiptScreen(orderId: idParam(s, 'orderId')),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _route(
                AppRoutes.account,
                const AccountScreen(),
                routes: [
                  overTabs(
                    AppRoutes.rewards,
                    AppRoutes.account,
                    (_) => const RewardsScreen(),
                  ),
                  overTabs(
                    AppRoutes.editProfile,
                    AppRoutes.account,
                    (_) => const EditProfileScreen(),
                  ),
                  overTabs(
                    AppRoutes.help,
                    AppRoutes.account,
                    (s) => HelpScreen(
                      orderId: int.tryParse(
                        s.uri.queryParameters['order'] ?? '',
                      ),
                    ),
                  ),
                  overTabs(
                    AppRoutes.inbox,
                    AppRoutes.account,
                    (_) => const InboxScreen(),
                  ),
                  overTabs(
                    AppRoutes.deleteAccount,
                    AppRoutes.account,
                    (_) => const DeleteAccountScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      _route(AppRoutes.staffQueue, const QueueScreen()),
      _route(AppRoutes.staffPos, const PosScreen()),
      _route(AppRoutes.staffDayClose, const DayCloseScreen()),
      _route(AppRoutes.designGallery, const DesignGalleryScreen()),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

GoRoute _route(
  AppRoute route,
  Widget screen, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  name: route.name,
  path: route.path,
  builder: (_, _) => screen,
  routes: routes,
);
