import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/core/widgets/stamp_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('reads its semantic label, not the drawing', (tester) async {
    await pumpBrew(
      tester,
      const StampBar(stamps: 7, semanticLabel: '7 of 10 stamps'),
    );
    expect(find.bySemanticsLabel('7 of 10 stamps'), findsOneWidget);
  });

  testWidgets('clamps stamps above the goal', (tester) async {
    await pumpBrew(tester, const StampBar(stamps: 14, semanticLabel: 'full'));
    final bar = tester.widget<FractionallySizedBox>(
      find.byType(FractionallySizedBox),
    );
    expect(bar.widthFactor, 1);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        const Column(
          children: [
            StampBar(stamps: 7, semanticLabel: '7 of 10'),
            SizedBox(height: 12),
            BrewCard(
              tone: BrewCardTone.inverse,
              child: StampBar(
                stamps: 7,
                semanticLabel: '7 of 10',
                style: StampBarStyle.cells,
              ),
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/stamp_bar.png'),
    );
  });
}
