import 'package:brewline_app/core/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('is announced as loading', (tester) async {
    await pumpBrew(tester, const LoadingSkeleton());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('golden (reduced motion, static frame)', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LoadingSkeleton(itemCount: 2),
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/loading_skeleton.png'),
    );
  });
}
