import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/features/day_close/data/day_close_repository.dart';
import 'package:brewline_app/features/day_close/presentation/day_close_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('closing needs a counted amount and shows it afterwards', (
    tester,
  ) async {
    final container = await pumpScreen(
      tester,
      const DayCloseScreen(),
      session: nida,
      shell: AppShell.staff,
    );
    await tester.pumpAndSettle();
    final close = find.widgetWithText(PrimaryButton, l10n.dayClose);
    expect(tester.widget<PrimaryButton>(close).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '82');
    await tester.pump();
    expect(find.text(l10n.dayDifferenceNone), findsOneWidget);

    await tester.ensureVisible(close);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text(l10n.dayConfirmTitle), findsOneWidget);
    await tester.tap(find.text(l10n.dayClose).last);
    await tester.pumpAndSettle();
    final days =
        container.read(dayCloseRepositoryProvider) as SampleDayCloseRepository;
    expect(days.day.countedCashMinor, 8200);
    expect(close, findsNothing);
  });
}
