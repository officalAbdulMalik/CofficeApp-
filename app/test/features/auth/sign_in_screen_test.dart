import 'package:brewline_app/core/auth/session_controller.dart';
import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

Future<void> enterPhone(WidgetTester tester, String phone) async {
  await tester.enterText(find.byType(TextField).first, phone);
  await tester.pump();
  await tester.tap(find.text(l10n.signInSendCode));
  await tester.pumpAndSettle();
}

/// The resend countdown ticks every second; let it finish so no timer
/// outlives the test.
Future<void> runOutResendTimer(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 31));

void main() {
  testWidgets('send code waits for a full phone number', (tester) async {
    await pumpScreen(tester, const SignInScreen(), session: null);
    expect(find.text(l10n.signInPhoneTitle), findsOneWidget);
    PrimaryButton button() => tester.widget(find.byType(PrimaryButton));

    await tester.enterText(find.byType(TextField).first, '300');
    await tester.pump();
    expect(button().onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '3001234567');
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('a wrong code shows an error', (tester) async {
    await pumpScreen(tester, const SignInScreen(), session: null);
    await enterPhone(tester, '3001234567');
    expect(find.text(l10n.signInCodeTitle), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '9999');
    await tester.pumpAndSettle();
    expect(find.text(l10n.signInCodeError), findsOneWidget);
    await runOutResendTimer(tester);
  });

  testWidgets('a returning customer signs in with the code', (tester) async {
    final container = await pumpScreen(
      tester,
      const SignInScreen(),
      session: null,
    );
    await enterPhone(tester, '3001234567');
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(sessionControllerProvider)?.displayName, 'Sara');
    await runOutResendTimer(tester);
  });

  testWidgets('a new customer is asked for a name', (tester) async {
    await pumpScreen(tester, const SignInScreen(), session: null);
    await enterPhone(tester, '3119876543');
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pumpAndSettle();
    expect(find.text(l10n.signInProfileTitle), findsOneWidget);
  });
}
