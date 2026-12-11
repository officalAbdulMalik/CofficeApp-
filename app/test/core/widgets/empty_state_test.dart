import 'package:brewline_app/core/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('renders copy and runs action', (tester) async {
    var taps = 0;
    await pumpBrew(
      tester,
      EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Past orders show here.',
        actionLabel: 'Browse the menu',
        onAction: () => taps++,
      ),
    );
    expect(find.text('No orders yet'), findsOneWidget);
    await tester.tap(find.text('Browse the menu'));
    expect(taps, 1);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          message: 'Your past orders will show up here.',
          actionLabel: 'Browse the menu',
          onAction: () {},
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/empty_state.png'),
    );
  });
}
