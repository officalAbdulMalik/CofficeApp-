import 'package:brewline_app/core/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names and paths are unique', () {
    final names = AppRoutes.all.map((r) => r.name);
    final paths = AppRoutes.all.map((r) => r.path);
    expect(names.toSet(), hasLength(names.length));
    expect(paths.toSet(), hasLength(paths.length));
  });

  test('match finds exact, nested and query paths', () {
    expect(AppRoutes.match('/menu'), AppRoutes.menu);
    expect(AppRoutes.match('/orders/42'), AppRoutes.orders);
    expect(AppRoutes.match('/staff/queue?branch=1'), AppRoutes.staffQueue);
    expect(AppRoutes.match('/menus'), isNull);
    expect(AppRoutes.match('/'), isNull);
  });

  test('customer tabs follow the bottom nav order', () {
    expect(AppRoutes.customerTabs, [
      AppRoutes.home,
      AppRoutes.menu,
      AppRoutes.orders,
      AppRoutes.account,
    ]);
  });
}
