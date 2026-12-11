import 'package:brewline_app/core/widgets/brew_card.dart';
import 'package:brewline_app/core/widgets/status_steps.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

const _labels = ['Received', 'Making', 'Ready'];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('announces each step state', (tester) async {
    await pumpBrew(tester, const StatusSteps(labels: _labels, currentIndex: 1));
    expect(find.bySemanticsLabel('Received, done'), findsOneWidget);
    expect(find.bySemanticsLabel('Making, in progress'), findsOneWidget);
    expect(find.bySemanticsLabel('Ready, not started'), findsOneWidget);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        const BrewCard(
          tone: BrewCardTone.inverse,
          child: StatusSteps(labels: _labels, currentIndex: 1),
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/status_steps.png'),
    );
  });
}
