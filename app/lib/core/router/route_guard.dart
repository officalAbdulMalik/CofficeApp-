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
