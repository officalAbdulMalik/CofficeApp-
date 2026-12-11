import 'package:brewline_app/core/widgets/bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('shows four localized tabs and reports taps', (tester) async {
    int? picked;
    await pumpBrew(
      tester,
      BottomNav(currentIndex: 0, onSelected: (i) => picked = i),
    );
    for (final label in ['Home', 'Menu', 'Orders', 'Account']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Orders'));
    expect(picked, 2);
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(BottomNav(currentIndex: 0, onSelected: (_) {})),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/bottom_nav.png'),
    );
  });
}
