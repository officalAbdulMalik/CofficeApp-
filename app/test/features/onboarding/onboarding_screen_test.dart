import 'package:brewline_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('Next walks through the three slides', (tester) async {
    await pumpScreen(tester, const OnboardingScreen(), session: null);
    expect(find.text(l10n.onboardingOrderTitle), findsOneWidget);

    await tester.tap(find.text(l10n.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingPickupTitle), findsOneWidget);

    await tester.tap(find.text(l10n.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingRewardsTitle), findsOneWidget);
    expect(find.text(l10n.onboardingGetStarted), findsOneWidget);
  });

  testWidgets('Skip is offered on the first slide', (tester) async {
    await pumpScreen(tester, const OnboardingScreen(), session: null);
    expect(find.text(l10n.commonSkip), findsOneWidget);
  });
}
