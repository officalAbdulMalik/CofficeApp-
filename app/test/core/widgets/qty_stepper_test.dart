import 'package:brewline_app/core/widgets/qty_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('increments and decrements within bounds', (tester) async {
    final values = <int>[];
    await pumpBrew(tester, QtyStepper(value: 1, max: 2, onChanged: values.add));
    await tester.tap(find.byTooltip('Less'));
    await tester.tap(find.byTooltip('More'));
    expect(values, [2]);
    expect(find.bySemanticsLabel('Quantity 1'), findsOneWidget);
  });

  testWidgets('more is disabled at max', (tester) async {
    final values = <int>[];
    await pumpBrew(tester, QtyStepper(value: 2, max: 2, onChanged: values.add));
    await tester.tap(find.byTooltip('More'));
    expect(values, isEmpty);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        Align(
          alignment: Alignment.centerLeft,
          child: QtyStepper(value: 2, onChanged: (_) {}),
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/qty_stepper.png'),
    );
  });
}
