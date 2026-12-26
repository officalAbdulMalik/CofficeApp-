import 'package:brewline_app/core/auth/session_controller.dart';
import 'package:brewline_app/features/account/presentation/account_screen.dart';
import 'package:brewline_app/features/account/presentation/delete_account_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('account shows the profile and settings', (tester) async {
    await pumpScreen(tester, const AccountScreen());
    expect(find.text('Sara Khan'), findsWidgets);
    expect(find.text(l10n.accountRewards), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.accountDelete), 200);
    expect(find.text(l10n.accountDelete), findsOneWidget);
  });

  testWidgets('guests see the sign-in prompt', (tester) async {
    await pumpScreen(tester, const AccountScreen(), session: null);
    expect(find.text(l10n.accountGuestTitle), findsOneWidget);
  });

  testWidgets('log out asks first, then signs out', (tester) async {
    final container = await pumpScreen(tester, const AccountScreen());
    await tester.scrollUntilVisible(find.text(l10n.accountLogOut), 200);
    await tester.tap(find.text(l10n.accountLogOut));
    await tester.pumpAndSettle();
    expect(find.text(l10n.accountLogOutTitle), findsOneWidget);
    await tester.tap(find.text(l10n.accountLogOut).last);
    await tester.pumpAndSettle();
    expect(container.read(sessionControllerProvider), isNull);
  });

  testWidgets('delete is locked until the box is ticked', (tester) async {
    await pumpScreen(tester, const DeleteAccountScreen());
    final delete = find.widgetWithText(FilledButton, l10n.deleteConfirm);
    expect(tester.widget<FilledButton>(delete).onPressed, isNull);

    await tester.tap(find.text(l10n.deleteConfirmCheckbox));
    await tester.pump();
    expect(tester.widget<FilledButton>(delete).onPressed, isNotNull);
  });
}
