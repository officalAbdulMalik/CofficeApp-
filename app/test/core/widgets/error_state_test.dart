import 'package:brewline_app/core/widgets/error_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('falls back to localized copy and retries', (tester) async {
    var retries = 0;
    await pumpBrew(tester, ErrorState(onRetry: () => retries++));
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(tester, goldenFrame(ErrorState(onRetry: () {})));
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/error_state.png'),
    );
  });
}
