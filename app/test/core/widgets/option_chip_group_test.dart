import 'package:brewline_app/core/widgets/option_chip_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

const _options = [
  OptionChip(value: 'S', label: 'Small', sublabel: '8 oz'),
  OptionChip(value: 'M', label: 'Medium', sublabel: '12 oz'),
  OptionChip(value: 'L', label: 'Large', sublabel: '16 oz', isEnabled: false),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('selecting an enabled chip reports its value', (tester) async {
    String? picked;
    await pumpBrew(
      tester,
      OptionChipGroup<String>(
        options: _options,
        selected: 'M',
        onChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.text('Small'));
    expect(picked, 'S');
  });

  testWidgets('disabled chip ignores taps and is struck through', (
    tester,
  ) async {
    String? picked;
    await pumpBrew(
      tester,
      OptionChipGroup<String>(
        options: _options,
        selected: 'M',
        onChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.text('Large'));
    expect(picked, isNull);
    final label = tester.widget<Text>(find.text('Large'));
    expect(label.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('exposes selected state to screen readers', (tester) async {
    await pumpBrew(
      tester,
      OptionChipGroup<String>(
        options: _options,
        selected: 'M',
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSemantics(find.text('Medium')),
      isSemantics(isSelected: true),
    );
  });

  for (final style in OptionChipStyle.values) {
    testWidgets('golden ${style.name}', (tester) async {
      await pumpBrew(
        tester,
        goldenFrame(
          OptionChipGroup<String>(
            options: _options,
            selected: 'M',
            style: style,
            onChanged: (_) {},
          ),
        ),
      );
      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/option_chip_group_${style.name}.png'),
      );
    });
  }
}
