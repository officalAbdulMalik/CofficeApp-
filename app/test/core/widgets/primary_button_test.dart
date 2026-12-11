import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('calls onPressed and shows trailing value', (tester) async {
    var taps = 0;
    await pumpBrew(
      tester,
      PrimaryButton(label: 'Add', trailing: r'$5.40', onPressed: () => taps++),
    );
    expect(find.text(r'$5.40'), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('loading blocks taps and keeps a semantic label', (tester) async {
    var taps = 0;
    await pumpBrew(
      tester,
      PrimaryButton(label: 'Pay', isLoading: true, onPressed: () => taps++),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
    expect(find.bySemanticsLabel('Pay'), findsOneWidget);
  });

  for (final theme in AppThemeId.values) {
    testWidgets('golden ${theme.name}', (tester) async {
      await pumpBrew(
        tester,
        goldenFrame(
          Column(
            children: [
              PrimaryButton(
                label: 'Add to cart',
                trailing: r'$5.40',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              const PrimaryButton(label: 'Order again', onPressed: null),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Delete my account',
                tone: PrimaryButtonTone.danger,
                onPressed: () {},
              ),
            ],
          ),
        ),
        theme: theme,
      );
      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/primary_button_${theme.name}.png'),
      );
    });
  }
}
