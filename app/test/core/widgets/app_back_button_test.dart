import 'package:brewline_app/core/widgets/app_back_button.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('has localized tooltip and 48 dp target', (tester) async {
    var taps = 0;
    await pumpBrew(tester, AppBackButton(onPressed: () => taps++));
    await tester.tap(find.byTooltip('Back'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(IconButton)).width,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        Row(
          children: [
            AppBackButton(onPressed: () {}),
            const SizedBox(width: 12),
            ColoredBox(
              color: AppPalettes.light.inverse,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AppBackButton(onPressed: () {}, isOnInverse: true),
              ),
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/app_back_button.png'),
    );
  });
}
