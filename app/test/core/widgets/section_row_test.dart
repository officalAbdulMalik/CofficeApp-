import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/core/widgets/section_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('tap fires and row is at least 48 tall', (tester) async {
    var taps = 0;
    await pumpBrew(tester, SectionRow(title: 'Help', onTap: () => taps++));
    await tester.tap(find.text('Help'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(SectionRow)).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        BrewCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SectionRow(
                title: 'Payment methods',
                subtitle: 'Visa ···· 4417',
                onTap: () {},
              ),
              SectionRow(
                title: 'Order notifications',
                subtitle: 'When your drink is ready',
                showDivider: false,
                trailing: Switch(value: true, onChanged: (_) {}),
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/section_row.png'),
    );
  });
}
