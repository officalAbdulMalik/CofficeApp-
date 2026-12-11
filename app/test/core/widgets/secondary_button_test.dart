import 'package:brewline_app/core/widgets/secondary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('renders, taps, meets touch target', (tester) async {
    var taps = 0;
    await pumpBrew(
      tester,
      SecondaryButton(label: 'Log out', onPressed: () => taps++),
    );
    await tester.tap(find.text('Log out'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(OutlinedButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(SecondaryButton(label: 'Keep my account', onPressed: () {})),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/secondary_button.png'),
    );
  });
}
