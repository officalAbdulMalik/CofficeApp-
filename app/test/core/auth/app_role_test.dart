import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/permission.dart';
import 'package:brewline_app/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('customers can only order ahead', () {
    expect(AppRole.customer.permissions, {Permission.orderAhead});
    expect(AppRole.customer.can(Permission.useStaffQueue), isFalse);
  });

  test('staff run the queue and POS but cannot approve refunds', () {
    expect(AppRole.staff.can(Permission.useStaffQueue), isTrue);
    expect(AppRole.staff.can(Permission.useCounterPos), isTrue);
    expect(AppRole.staff.can(Permission.manageAvailability), isTrue);
    expect(AppRole.staff.can(Permission.clockInOut), isTrue);
    expect(AppRole.staff.can(Permission.approveRefunds), isFalse);
    expect(AppRole.staff.can(Permission.orderAhead), isFalse);
  });

  test('managers add refunds; owners add every branch', () {
    expect(AppRole.manager.can(Permission.approveRefunds), isTrue);
    expect(AppRole.manager.can(Permission.manageAllBranches), isFalse);
    expect(AppRole.owner.permissions, containsAll(AppRole.manager.permissions));
    expect(AppRole.owner.can(Permission.manageAllBranches), isTrue);
  });

  test('only customers get the phone shell', () {
    expect(AppRole.customer.shell, AppShell.customer);
    for (final role in [AppRole.staff, AppRole.manager, AppRole.owner]) {
      expect(role.shell, AppShell.staff);
    }
  });

  test('unknown API roles fall back to customer', () {
    expect(AppRole.fromApi('manager'), AppRole.manager);
    expect(AppRole.fromApi('superadmin'), AppRole.customer);
    expect(AppRole.fromApi(null), AppRole.customer);
  });
}
