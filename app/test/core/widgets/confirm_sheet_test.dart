import 'package:brewline_app/core/widgets/confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_brew.dart';

void main() {
  setUpAll(loadAppFonts);

  /// Opens the sheet and returns a getter for its eventual result.
  Future<bool? Function()> open(WidgetTester tester) async {
    bool? result;
    await pumpBrew(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await ConfirmSheet.show(
              context,
              title: 'Log out?',
              message: 'Stamps stay saved.',
              confirmLabel: 'Log out',
            );
          },
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  testWidgets('confirm resolves true', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(result(), isTrue);
  });

  testWidgets('cancel uses localized label and resolves false', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsNothing);
    expect(result(), isFalse);
  });

  testWidgets('golden', (tester) async {
    await pumpBrew(
      tester,
      goldenFrame(
        const ConfirmSheet(
          title: 'Log out of Brewline?',
          message: 'Your stamps and order history stay saved.',
          confirmLabel: 'Log out',
        ),
      ),
    );
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/confirm_sheet.png'),
    );
  });
}
