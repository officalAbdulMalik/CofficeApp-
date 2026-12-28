import '../auth/permission.dart';
import '../auth/session.dart';
import 'routes.dart';

/// The single redirect rule set for the app (section 14.4). Pure, so every
/// case is unit tested. Returns the path to go to, or null to stay.
String? resolveRedirect({
  required String location,
  required Session? session,
  required bool hasSeenOnboarding,
  required bool isDeveloperBuild,
}) {
  final isStaff = session?.can(Permission.useStaffQueue) ?? false;
  final landing = isStaff ? AppRoutes.staffQueue : AppRoutes.home;
  final route = AppRoutes.match(location);

  String? goTo(AppRoute target) =>
      Uri.parse(location).path == target.path ? null : target.path;

  if (route?.access == RouteAccess.developer) {
    return isDeveloperBuild ? null : goTo(landing);
  }
  // Signed-in users, including staff tablets, skip the onboarding slides.
  if (!hasSeenOnboarding && session == null) {
    return goTo(AppRoutes.onboarding);
  }
  if (route == null) return goTo(landing);

  // Sign in may name a screen to return to, e.g. checkout.
  if (session != null && route == AppRoutes.signIn) {
    final from = _returnPath(location);
    if (from != null && !isStaff) return from;
  }

  return switch (route.access) {
    RouteAccess.entry =>
      session != null || (route == AppRoutes.onboarding && hasSeenOnboarding)
          ? goTo(landing)
          : null,
    RouteAccess.customer => isStaff ? goTo(landing) : null,
    RouteAccess.signedIn =>
      session == null
          ? goTo(AppRoutes.signIn)
          : (isStaff ? goTo(landing) : null),
    RouteAccess.staff =>
      session == null
          ? goTo(AppRoutes.signIn)
          : (isStaff ? null : goTo(landing)),
    RouteAccess.developer => null,
  };
}

/// The `from` query value when it names a customer screen in this app;
/// anything else (other hosts, entry screens) is ignored.
String? _returnPath(String location) {
  final from = Uri.parse(location).queryParameters['from'];
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  final access = AppRoutes.match(from)?.access;
  return access == RouteAccess.customer || access == RouteAccess.signedIn
      ? from
      : null;
}
