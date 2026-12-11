import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('tappable card fires onTap', (tester) async {
    var taps = 0;
    await pumpBrew(
      tester,
      BrewCard(onTap: () => taps++, child: const Text('Ember')),
    );
    await tester.tap(find.text('Ember'));
    expect(taps, 1);
  });

  testWidgets('inverse card recolors theme text to onInverse', (tester) async {
    await pumpBrew(
      tester,
      BrewCard(
        tone: BrewCardTone.inverse,
        child: Builder(
          builder: (context) =>
              Text('Usual', style: Theme.of(context).textTheme.titleSmall),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('Usual'));
    expect(text.style?.color, AppPalettes.light.onInverse);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        const Column(
          children: [
            BrewCard(child: Text('Surface card')),
            SizedBox(height: 12),
            BrewCard(tone: BrewCardTone.inverse, child: Text('Inverse card')),
            SizedBox(height: 12),
            BrewCard(tone: BrewCardTone.feature, child: Text('Feature card')),
          ],
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/brew_card.png'),
    );
  });
}
