/// Who may open a route. The router's `redirect` enforces it.
enum RouteAccess {
  /// Anyone, including guests and users who have not seen onboarding.
  entry,

  /// Customer shell: guests may browse (section 8, "Browse as guest").
  customer,

  /// Requires a signed-in user (customer or above).
  signedIn,

  /// Requires `Permission.useStaffQueue`.
  staff,

  /// Debug builds only.
  developer,
}

/// A named route. Navigate with `context.goNamed(AppRoutes.menu.name)`.
final class AppRoute {
  const AppRoute(this.name, this.path, this.access);

  final String name;
  final String path;
  final RouteAccess access;
}

/// Every route path and name. No path string literals anywhere else
/// (section 14.4).
abstract final class AppRoutes {
  static const onboarding = AppRoute(
    'onboarding',
    '/onboarding',
    RouteAccess.entry,
  );
  static const signIn = AppRoute('signIn', '/sign-in', RouteAccess.entry);

  // Customer bottom tabs, in `BottomNav` order.
  static const home = AppRoute('home', '/home', RouteAccess.customer);
  static const menu = AppRoute('menu', '/menu', RouteAccess.customer);
  static const orders = AppRoute('orders', '/orders', RouteAccess.customer);
  static const account = AppRoute('account', '/account', RouteAccess.customer);

  /// Customize a menu item; pushed over the tabs.
  static const menuItem = AppRoute(
    'menuItem',
    '/menu/item/:itemId',
    RouteAccess.customer,
  );
  static const cart = AppRoute('cart', '/menu/cart', RouteAccess.customer);
  static const orderReceipt = AppRoute(
    'orderReceipt',
    '/orders/:orderId',
    RouteAccess.customer,
  );
  static const orderStatus = AppRoute(
    'orderStatus',
    '/orders/live/:orderId',
    RouteAccess.customer,
  );
  static const rewards = AppRoute(
    'rewards',
    '/account/rewards',
    RouteAccess.signedIn,
  );
  static const editProfile = AppRoute(
    'editProfile',
    '/account/edit',
    RouteAccess.signedIn,
  );

  /// Takes an optional `order` query value to report a problem with it.
  static const help = AppRoute('help', '/account/help', RouteAccess.signedIn);
  static const inbox = AppRoute(
    'inbox',
    '/account/inbox',
    RouteAccess.signedIn,
  );
  static const deleteAccount = AppRoute(
    'deleteAccount',
    '/account/delete',
    RouteAccess.signedIn,
  );

  static const staffQueue = AppRoute(
    'staffQueue',
    '/staff/queue',
    RouteAccess.staff,
  );

  static const staffPos = AppRoute('staffPos', '/staff/pos', RouteAccess.staff);

  static const staffDayClose = AppRoute(
    'staffDayClose',
    '/staff/day-close',
    RouteAccess.staff,
  );

  static const designGallery = AppRoute(
    'designGallery',
    '/dev/design-system',
    RouteAccess.developer,
  );

  static const customerTabs = [home, menu, orders, account];

  static const all = [
    onboarding,
    signIn,
    ...customerTabs,
    menuItem,
    cart,
    orderReceipt,
    orderStatus,
    rewards,
    editProfile,
    help,
    inbox,
    deleteAccount,
    staffQueue,
    staffPos,
    staffDayClose,
    designGallery,
  ];

  /// The route [location] belongs to, by longest path prefix, so nested
  /// paths such as `/orders/42` inherit their parent's access.
  static AppRoute? match(String location) {
    final path = Uri.parse(location).path;
    AppRoute? best;
    for (final route in all) {
      final isMatch = path == route.path || path.startsWith('${route.path}/');
      if (isMatch && (best == null || route.path.length > best.path.length)) {
        best = route;
      }
    }
    return best;
  }
}
