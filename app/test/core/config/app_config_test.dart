import 'package:brewline_app/core/config/app_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phones use the 390 x 844 customer artboard', () {
    expect(
      AppConfig.designSizeFor(AppShell.customer, const Size(320, 568)),
      AppConfig.customerDesignSize,
    );
    expect(
      AppConfig.designSizeFor(AppShell.customer, const Size(430, 932)),
      AppConfig.customerDesignSize,
    );
  });

  test('customer scale is capped at 1.3x on tablets', () {
    const ipad = Size(820, 1180);
    final design = AppConfig.designSizeFor(AppShell.customer, ipad);
    expect(
      ipad.width / design.width,
      closeTo(AppConfig.customerMaxScale, 1e-9),
    );
  });

  test('staff always uses the 1194 x 834 artboard', () {
    expect(
      AppConfig.designSizeFor(AppShell.staff, const Size(1366, 1024)),
      AppConfig.staffDesignSize,
    );
  });
}
