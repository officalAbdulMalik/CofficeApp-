import '../config/app_config.dart';
import 'permission.dart';

/// Signed-in user roles from the API. A guest has no session at all.
enum AppRole {
  customer,
  staff,
  manager,
  owner;

  /// Parses the API `role` value; unknown roles fall back to the least
  /// privileged one so a new backend role never unlocks staff screens.
  static AppRole fromApi(String? value) => AppRole.values.firstWhere(
    (role) => role.name == value,
    orElse: () => AppRole.customer,
  );

  Set<Permission> get permissions => switch (this) {
    AppRole.customer => const {Permission.orderAhead},
    AppRole.staff => _staff,
    AppRole.manager => {..._staff, Permission.approveRefunds},
    AppRole.owner => {
      ..._staff,
      Permission.approveRefunds,
      Permission.manageAllBranches,
    },
  };

  bool can(Permission permission) => permissions.contains(permission);

  /// Customers get the phone shell; everyone else the staff tablet shell.
  AppShell get shell =>
      this == AppRole.customer ? AppShell.customer : AppShell.staff;

  static const _staff = {
    Permission.useStaffQueue,
    Permission.useCounterPos,
    Permission.manageAvailability,
    Permission.clockInOut,
  };
}
