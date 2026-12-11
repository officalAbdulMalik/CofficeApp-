import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/onboarding_controller.dart';
import '../core/auth/session_controller.dart';
import '../core/router/route_guard.dart';
import '../core/router/routes.dart';
import '../core/theme/context_ext.dart';
import '../features/coming_soon/presentation/coming_soon_screen.dart';
import '../features/customer_shell/presentation/customer_shell_screen.dart';
import '../features/design_gallery/presentation/design_gallery_screen.dart';

/// Builds the route tree. Lives outside `core` because it wires feature
/// screens together; paths, names and redirect rules stay in `core/router`.
final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever sign-in or onboarding state changes.
  final refresh = ValueNotifier(0);
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.value++)
    ..listen(onboardingControllerProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.home.path,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      location: state.uri.toString(),
      session: ref.read(sessionControllerProvider),
      hasSeenOnboarding: ref.read(onboardingControllerProvider),
      isDeveloperBuild: kDebugMode,
    ),
    routes: [
      _route(
        AppRoutes.onboarding,
        (context) => ComingSoonScreen(
          title: context.l10n.onboardingTitle,
          actionLabel: context.l10n.commonSkip,
          onAction: () =>
              ref.read(onboardingControllerProvider.notifier).markSeen(),
        ),
      ),
      _route(
        AppRoutes.signIn,
        (context) => ComingSoonScreen(
          title: context.l10n.signInTitle,
          actionLabel: context.l10n.signInBrowseAsGuest,
          onAction: () => context.goNamed(AppRoutes.home.name),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            CustomerShellScreen(navigationShell: shell),
        branches: [
          for (final (tab, title) in _customerTabTitles)
            StatefulShellBranch(
              routes: [
                _route(
                  tab,
                  (context) => ComingSoonScreen(title: title(context)),
                ),
              ],
            ),
        ],
      ),
      _route(
        AppRoutes.staffQueue,
        (context) => ComingSoonScreen(
          title: context.l10n.staffQueueTitle,
          actionLabel: context.l10n.accountLogOut,
          onAction: () =>
              ref.read(sessionControllerProvider.notifier).signOut(),
        ),
      ),
      _route(AppRoutes.designGallery, (_) => const DesignGalleryScreen()),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

GoRoute _route(AppRoute route, WidgetBuilder builder) => GoRoute(
  name: route.name,
  path: route.path,
  builder: (context, _) => builder(context),
);

final _customerTabTitles = <(AppRoute, String Function(BuildContext))>[
  (AppRoutes.home, (c) => c.l10n.navHome),
  (AppRoutes.menu, (c) => c.l10n.navMenu),
  (AppRoutes.orders, (c) => c.l10n.navOrders),
  (AppRoutes.account, (c) => c.l10n.navAccount),
];
